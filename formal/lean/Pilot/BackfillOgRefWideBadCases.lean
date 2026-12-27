import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRefWideBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 6)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.bindView 7)),
    (.endChild 8),
    (.fallTo 9),
    (.borrow .Shared (.Via 0 []) 10),
    (.openRegion .block 11),
    (.eval (.atom (.lit (.int (3)))) (.store (.Via 1 [.Snd]) 12)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.atom (.lit (.record (.record (.int (5)) (.int (6))) (.int (0))))) (.store (.Owner (0, [])) 16)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 17)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((13, [(.record (.record (.int false) (.int false)) (.int false))]), []), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.int ())))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.int ())))] (.owned (.int ())) [(.unit ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgRefWideBad

namespace Core0.OgReturnAfter
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 []) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 11)),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 2 15),
    (.perform (.touch 1) 16),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 17)),
    (.perform (.last 1) 18),
    (.declare 4 19),
    (.declare 5 20),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 21)),
    (.eval (.call 7 [(.lend (.Owner (5, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.perform (.last 1) 23),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 25),
    (.eval (.call 2 []) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.int false)]), []), (([], []), [])),
    (((5, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((8, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_8 : List Row8 := [
    (((16, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int true), (.unit false), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((24, []), []), (([], []), [])),
    (((25, []), [((.lOpen .block), [])]), (([], []), [])),
    (((26, []), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((28, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((29, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((30, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30)]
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

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 1 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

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
end Core0.OgReturnAfter

namespace Core0.OgReturnLive
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 []) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 11)),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 3 15),
    (.perform (.touch 1) 16),
    (.eval (.call 7 [(.takeExpr (.call 0 [(.lend (.Owner (0, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (3, [])) 17)),
    (.perform (.last 1) 18),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 20),
    (.eval (.call 2 []) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.int false)]), []), (([], []), [])),
    (((5, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((8, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_8 : List Row8 := [
    (((16, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_0 : List Row8 := [
    (((19, []), []), (([], []), [])),
    (((20, []), [((.lOpen .block), [])]), (([], []), [])),
    (((21, []), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((22, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((23, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((24, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((25, [(.int true), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgReturnLive

namespace Core0.OgReturnNames
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 8)),
    (.declare 1 9),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 10)),
    (.perform (.watch 2 (1, []) []) 11),
    (.declare 4 12),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 13 16)),
    (.openRegion .block 14),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (4, [])) 15)),
    (.fallTo 21),
    (.openRegion .block 17),
    (.perform (.touch 2) 18),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 19)),
    (.perform (.last 2) 20),
    (.fallTo 21),
    (.perform (.last 2) 22)]

def code_22 : List Node := [
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 24),
    (.declare 0 25),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [])) 26)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 27)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((12, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_1_8 : List Row8 := [
    (((13, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((16, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((14, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((17, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((15, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((18, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((21, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((19, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_1_16 : List Row8 := [
    (((22, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, [(.int false)]), []), (([], []), [])),
    (((24, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((25, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((28, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((29, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((30, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((31, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgReturnNames

namespace Core0.OgSettledTest
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 7 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.move (0, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 10 [(.takeExpr (.call 9 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 8)),
    (.declare 3 9),
    (.eval (.call 12 [(.takeExpr (.call 11 [(.lend (.Owner (2, []))), (.lend (.Via 1 [.Fst]))])), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 10)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 12),
    (.declare 2 13),
    (.eval (.call 10 [(.takeExpr (.call 9 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 14)),
    (.declare 3 15),
    (.eval (.call 11 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 18),
    (.declare 2 19),
    (.declare 4 20),
    (.declare 3 21),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 22))]

def code_22 : List Node := [
    (.borrow .Shared (.Via 0 []) 23),
    (.eval (.atom (.copyInt (.Via 2 []))) (.store (.Owner (3, [.Fst])) 24)),
    (.eval (.call 0 []) (.store (.Owner (3, [.Snd])) 25)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 26)),
    (.endChild 27),
    (.fallTo 28),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 29 32)),
    (.openRegion .block 30),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 34)),
    (.fallTo 35),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 37),
    (.declare 2 38),
    (.eval (.call 10 [(.takeExpr (.call 9 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 39)),
    (.declare 3 40),
    (.eval (.call 12 [(.takeExpr (.call 11 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))])), (.takeLiteral (.int (5)))]) (.store (.Owner (3, [])) 41)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 43),
    (.declare 1 44)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 45)),
    (.openRegion (.iter 45 45) 46),
    (.declare 3 47),
    (.declare 2 48),
    (.borrow .Shared (.Via 0 []) 49),
    (.eval (.call 13 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 50)),
    (.eval (.call 4 [(.lend (.Via 1 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 51)),
    (.endChild 52),
    (.fallTo 53),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 54 58)),
    (.openRegion .block 55),
    (.eval (.call 13 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 56)),
    (.fallTo 57),
    (.continueLoop),
    (.fallTo 59),
    (.declare 4 60),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 61)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 62)),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeMove (4, []))]) (.ignore 63)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 65),
    (.declare 2 66)]

def code_66 : List Node := [
    (.declare 4 67),
    (.declare 3 68),
    (.borrow .Shared (.Via 0 []) 69),
    (.eval (.call 13 [(.lend (.Via 2 [])), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 70)),
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 71)),
    (.endChild 72),
    (.fallTo 73),
    (.eval (.call 13 [(.lend (.Owner (4, []))), (.takeLiteral (.int (0)))]) (.test 74 77)),
    (.openRegion .block 75),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 76)),
    (.fallTo 80),
    (.openRegion .block 78),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [])) 79)),
    (.fallTo 80),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 82),
    (.declare 0 83),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 84)),
    (.eval (.call 14 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 85)),
    (.declare 1 86),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [])) 87)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 88))]

def code_88 : List Node := [
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 89)),
    (.declare 2 90),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 91)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 92)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((11, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((17, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((25, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((32, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((30, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((33, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((31, [(.int false), (.int false), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((37, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((38, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((39, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((40, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((42, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((43, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((44, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((45, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((46, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 45 45)), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((47, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 45 45)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((48, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((49, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_5_8 : List Row8 := [
    (((50, [(.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((51, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((52, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [(.lHidden, []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((53, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((54, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((58, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((55, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((59, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_5_16 : List Row8 := [
    (((56, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((60, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((57, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((61, [(.int false), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((62, [(.int false), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((63, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), []))]

def table_6_0 : List Row8 := [
    (((64, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((65, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((66, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((67, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((68, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((69, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((70, [(.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((71, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), []))]

def table_6_8 : List Row8 := [
    (((72, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((73, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((74, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((77, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((75, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((78, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((76, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), [])),
    (((79, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), []))]

def table_6_16 : List Row8 := [
    (((80, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]), (([], []), []))]

def table_7_0 : List Row8 := [
    (((81, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((82, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((83, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((84, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((85, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((86, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((87, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((88, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_7_8 : List Row8 := [
    (((89, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((90, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((91, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((92, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_8_0 : List Row8 := [
    (((93, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((94, [(.int false)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((95, [(.int true)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((96, [(.int false), (.int false)]), []), (([], []), []))]

def table_12_0 : List Row8 := [
    (((97, [(.int true), (.int true)]), []), (([], []), []))]

def table_13_0 : List Row8 := [
    (((98, [(.int false), (.int true)]), []), (([], []), []))]

def table_14_0 : List Row8 := [
    (((99, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 81), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 93), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 94), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 95), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 96), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 97), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 98), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 99)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8 ++ table_3_16),
  (table_4_0),
  (table_5_0 ++ table_5_8 ++ table_5_16),
  (table_6_0 ++ table_6_8 ++ table_6_16),
  (table_7_0 ++ table_7_8),
  (table_8_0),
  (table_9_0),
  (table_10_0),
  (table_11_0),
  (table_12_0),
  (table_13_0),
  (table_14_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 4 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (by rfl))))

theorem frame_5_0 : segment (rows evidence 5) (check g own ph evidence 5) 0 5 = true := by rfl
theorem frame_5_5 : segment (rows evidence 5) (check g own ph evidence 5) 5 5 = true := by rfl
theorem frame_5_10 : segment (rows evidence 5) (check g own ph evidence 5) 10 5 = true := by rfl
theorem frame_5_15 : segment (rows evidence 5) (check g own ph evidence 5) 15 5 = true := by rfl
theorem frame_5_20 : segment (rows evidence 5) (check g own ph evidence 5) 20 2 = true := by rfl
theorem frame_5 : (rows evidence 5).all (check g own ph evidence 5) = true :=
  OgRows.advance frame_5_0 (
    OgRows.advance frame_5_5 (
    OgRows.advance frame_5_10 (
    OgRows.advance frame_5_15 (
    OgRows.advance frame_5_20 (by rfl)))))

theorem frame_6_0 : segment (rows evidence 6) (check g own ph evidence 6) 0 5 = true := by rfl
theorem frame_6_5 : segment (rows evidence 6) (check g own ph evidence 6) 5 5 = true := by rfl
theorem frame_6_10 : segment (rows evidence 6) (check g own ph evidence 6) 10 5 = true := by rfl
theorem frame_6_15 : segment (rows evidence 6) (check g own ph evidence 6) 15 2 = true := by rfl
theorem frame_6 : (rows evidence 6).all (check g own ph evidence 6) = true :=
  OgRows.advance frame_6_0 (
    OgRows.advance frame_6_5 (
    OgRows.advance frame_6_10 (
    OgRows.advance frame_6_15 (by rfl))))

theorem frame_7_0 : segment (rows evidence 7) (check g own ph evidence 7) 0 5 = true := by rfl
theorem frame_7_5 : segment (rows evidence 7) (check g own ph evidence 7) 5 5 = true := by rfl
theorem frame_7_10 : segment (rows evidence 7) (check g own ph evidence 7) 10 2 = true := by rfl
theorem frame_7 : (rows evidence 7).all (check g own ph evidence 7) = true :=
  OgRows.advance frame_7_0 (
    OgRows.advance frame_7_5 (
    OgRows.advance frame_7_10 (by rfl)))

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_1 :
    (((List.zip g.functions evidence).drop 1).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_2 :
    (((List.zip g.functions evidence).drop 2).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_3 :
    (((List.zip g.functions evidence).drop 3).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_3) (by rfl)) (by rfl)

theorem function_4 :
    (((List.zip g.functions evidence).drop 4).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_5 :
    (((List.zip g.functions evidence).drop 5).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_5) (by rfl)) (by rfl)

theorem function_6 :
    (((List.zip g.functions evidence).drop 6).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_6) (by rfl)) (by rfl)

theorem function_7 :
    (((List.zip g.functions evidence).drop 7).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_7) (by rfl)) (by rfl)

theorem function_8 :
    (((List.zip g.functions evidence).drop 8).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_9 :
    (((List.zip g.functions evidence).drop 9).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_10 :
    (((List.zip g.functions evidence).drop 10).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_11 :
    (((List.zip g.functions evidence).drop 11).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_12 :
    (((List.zip g.functions evidence).drop 12).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_13 :
    (((List.zip g.functions evidence).drop 13).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_14 :
    (((List.zip g.functions evidence).drop 14).take 1).all (OgRows.valid g ifc own ph) = true := by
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
    nextFrame function_11 (
    nextFrame function_12 (
    nextFrame function_13 (
    nextFrame function_14 (
    by rfl)))))))))))))))
end Core0.OgSettledTest

namespace Core0.OgSettledTestBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 2 8),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 9)),
    (.declare 3 10),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))])), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 11)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 13),
    (.declare 0 14),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 15)),
    (.declare 2 16),
    (.declare 1 17),
    (.borrow .Shared (.Owner (0, [])) 18),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 19)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 20)),
    (.endChild 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 23 25)),
    (.openRegion .block 24),
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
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
    (((6, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((12, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((26, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((28, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((29, [(.int false), (.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((30, [(.int true), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((31, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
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
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgSettledTestBad

namespace Core0.OgSliceBounds
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 10)),
    (.fallTo 11),
    (.continueLoop),
    (.fallTo 13),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 15),
    (.eval (.call 7 [(.takeExpr (.call 5 [(.lend (.Via 0 []))])), (.takeExpr (.call 5 [(.lend (.Via 1 []))]))]) (.test 16 18)),
    (.openRegion .block 17),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.declare 2 19),
    (.declare 3 20),
    (.eval (.call 5 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 21)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 22))]

def code_22 : List Node := [
    (.declare 4 23),
    (.eval (.call 8 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Via 1 []))]))]) (.store (.Owner (4, [])) 24)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 26),
    (.declare 1 27),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 28)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 30),
    (.declare 2 31),
    (.declare 3 32),
    (.declare 4 33),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (3, [])) 34)),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 35)),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 36)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 38),
    (.declare 0 39),
    (.eval (.call 9 []) (.store (.Owner (0, [])) 40)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 41)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2)))]) (.ignore 42)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3)))]) (.ignore 43)),
    (.declare 1 44)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 45)),
    (.declare 2 46),
    (.eval (.call 9 []) (.store (.Owner (2, [])) 47)),
    (.declare 3 48),
    (.eval (.call 9 []) (.store (.Owner (3, [])) 49)),
    (.eval (.call 10 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.ignore 50)),
    (.declare 4 51),
    (.declare 6 52),
    (.declare 7 53),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (6, [])) 54)),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.store (.Owner (7, [])) 55)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 56)),
    (.declare 5 57),
    (.declare 8 58),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2)))]) (.store (.Owner (8, [])) 59)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.store (.Owner (5, [])) 60)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 61),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 62),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 63)),
    (.declare 9 64),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (9, [])) 65)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (9, [])))]) (.ignore 66))]

def code_66 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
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
    (((7, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((12, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((14, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((22, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((25, [(.int false), (.int false)]), []), (([], []), [])),
    (((26, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((29, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((30, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((32, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((33, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((37, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((38, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((39, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((45, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((53, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_24 : List Row8 := [
    (((61, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((67, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((68, [(.int false), (.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((69, [(.int true), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((70, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((71, []), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((72, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0),
  (table_3_0),
  (table_4_0 ++ table_4_8 ++ table_4_16 ++ table_4_24),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 3 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 5 = true := by rfl
theorem frame_4_25 : segment (rows evidence 4) (check g own ph evidence 4) 25 5 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (
    OgRows.advance frame_4_25 (by rfl))))))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgSliceBounds

namespace Core0.OgSliceBoundsBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 10)),
    (.fallTo 11),
    (.continueLoop),
    (.fallTo 13),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 15),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 18)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2)))]) (.ignore 19)),
    (.declare 1 20),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 21)),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeLiteral (.int (5)))]) (.ignore 22))]

def code_22 : List Node := [
    (.declare 2 23),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 24)),
    (.perform (.watchMut 6 (0, []) []) 25),
    (.declare 5 26),
    (.declare 6 27),
    (.declare 7 28),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [])) 29)),
    (.eval (.call 6 [(.takeExpr (.call 2 [(.lend (.Owner (0, [])))])), (.takeLiteral (.int (1)))]) (.store (.Owner (7, [])) 30)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 31)),
    (.perform (.lastMut 6) 32),
    (.openRegion .block 33),
    (.declare 3 34),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 35)),
    (.openRegion .block 36),
    (.declare 8 37),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (8, [])) 38)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (8, [])) 39)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeMove (8, []))]) (.ignore 40)),
    (.fallTo 41),
    (.fallTo 42),
    (.perform (.watchMut 6 (0, []) []) 43),
    (.perform (.lastMut 6) 44)]

def code_44 : List Node := [
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 45),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((12, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((14, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((22, [(.int true), (.int true), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int true), (.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int true), (.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 6 (0, []) [])])),
    (((26, [(.int true), (.int true), (.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 6 (0, []) [])])),
    (((27, [(.int true), (.int true), (.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 6 (0, []) [])])),
    (((28, [(.int true), (.int true), (.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 6 (0, []) [])])),
    (((29, [(.int true), (.int true), (.int true), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 6 (0, []) [])]))]

def table_2_0 : List Row8 := [
    (((46, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((47, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((48, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((49, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((50, [(.int true), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0),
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
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgSliceBoundsBad

namespace Core0.OgSliceParam
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 8)),
    (.declare 5 9),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (5, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]) (.test 12 17)),
    (.openRegion .block 13),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (2, [])) 14)),
    (.fallTo 15),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 16)),
    (.continueLoop),
    (.fallTo 18),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 22))]

def code_22 : List Node := [
    (.declare 1 23),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (1, [])) 24)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 25)),
    (.declare 2 26),
    (.declare 3 27),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 28)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (2, [])) 29)),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.ignore 30)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 31),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((15, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((19, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((27, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((32, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((33, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((34, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((35, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((36, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((37, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0 ++ table_1_8),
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

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (by rfl))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgSliceParam
