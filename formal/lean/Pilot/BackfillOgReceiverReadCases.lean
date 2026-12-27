import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgReceiverRead
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 4)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 5)),
    (.declare 1 6),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [])) 10)),
    (.declare 3 11),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 13)),
    (.declare 4 14),
    (.declare 5 15),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (5, [])) 16)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 17)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.ignore 18)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 19),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 20)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 1 23),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (1, [])) 24)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 26),
    (.declare 2 27),
    (.eval (.call 8 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 28)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 30),
    (.declare 2 31),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 32)),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 33)),
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeMove (2, []))]) (.ignore 34)),
    (.eval (.call 8 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Via 0 [.Snd]) 35)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 37),
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 8 [(.lend (.Via 1 [])), (.lend (.Via 2 []))]))]) (.ignore 38)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((17, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((21, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((22, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((24, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((25, [(.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((26, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((28, [(.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((29, [(.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((30, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((32, [(.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((33, [(.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((34, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((35, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((37, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((38, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((39, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((40, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((41, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((42, [(.int false), (.int false)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((43, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_7_0),
  (table_8_0),
  (table_9_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (by rfl))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 2 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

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
end Core0.OgReceiverRead

namespace Core0.OgReceiverReadBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 7)),
    (.perform (.watch 1 (0, [.Fst]) []) 8),
    (.declare 3 9),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 10)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 11)),
    (.perform (.touch 1) 12),
    (.perform (.last 1) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 16),
    (.declare 1 17),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 20),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst]))]) (.ignore 21)),
    (.eval (.call 7 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Via 0 [.Snd]) 22))]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int false)), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.int true)), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), [])),
    (((10, [(.record (.int true) (.int true)), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((15, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((16, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((20, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((22, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((25, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((27, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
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
end Core0.OgReceiverReadBad

namespace Core0.OgRecursiveList
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 5)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7)]
  (code_0)
  [none, none, none, none, none, none, none, none]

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgRecursiveList

namespace Core0.OgRefEarlyBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 5 5),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 6)),
    (.declare 6 7),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 8)),
    (.declare 1 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 11)),
    (.endChild 12),
    (.fallTo 13),
    (.declare 4 14),
    (.borrow .Shared (.Via 0 []) 15),
    (.borrow .Shared (.Owner (1, [])) 16),
    (.openRegion .block 17),
    (.perform (.inspect (.copyInt (.Owner (5, [.Fst])))) 18),
    (.eval (.call 0 [(.lend (.Via 2 [])), (.lend (.Owner (1, [])))]) (.bindView 19)),
    (.endChild 20),
    (.fallTo 21),
    (.borrow .Shared (.Via 2 []) 22)]

def code_22 : List Node := [
    (.borrow .Shared (.Owner (1, [])) 23),
    (.openRegion .block 24),
    (.perform (.inspect (.copyInt (.Owner (6, [.Fst])))) 25),
    (.fallTo 26),
    (.endChild 27),
    (.fallTo 28),
    (.endChild 29),
    (.fallTo 30),
    (.fallTo 31),
    (.endChild 32),
    (.fallTo 33),
    (.endChild 34),
    (.fallTo 35),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [])) 36)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) .give),
    (.openRegion .block 38),
    (.declare 6 39),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 40)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.test 41 46)),
    (.openRegion .block 42),
    (.declare 4 43),
    (.eval (.call 4 []) (.store (.Owner (4, [])) 44))]

def code_44 : List Node := [
    (.perform (.watch 5 (4, []) []) 45),
    (.fallTo 49),
    (.openRegion .block 47),
    (.perform (.watch 5 (6, []) []) 48),
    (.fallTo 49),
    (.perform (.touch 5) 50),
    (.perform (.last 5) 51),
    (.perform (.last 5) 52),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst, .Fst])) 56)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst, .Snd])) 57)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 58)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 59)),
    (.declare 1 60),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 61)),
    (.declare 2 62),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 63)),
    (.declare 3 64),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (3, [])) 65)),
    (.declare 4 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (4, [])) 67)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.lend (.Owner (2, []))), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 68)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.unit false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.unit false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.unit false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((16, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((17, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((19, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((21, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((22, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((23, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((24, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((25, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((26, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((27, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((28, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((29, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((30, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((31, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((32, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((33, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((34, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((35, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((36, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.unit false), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((37, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((38, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((39, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((40, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((46, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((42, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((47, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((43, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((48, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([(5, (.loan (.loc (6, []))))], [(5, [])]), [])),
    (((44, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((49, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([(5, (.loan (.loc (6, []))))], [(5, [])]), [])),
    (((45, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([(5, (.loan (.loc (4, []))))], [(5, [])]), [])),
    (((50, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([(5, (.loan (.loc (6, []))))], [(5, [])]), [])),
    (((51, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((52, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((53, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((54, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((55, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.record (.record (.int true) (.int false)) (.int false)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((57, [(.record (.record (.int true) (.int true)) (.int false)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((58, [(.record (.record (.int true) (.int true)) (.int true)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((59, [(.record (.record (.int true) (.int true)) (.int true)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((60, [(.record (.record (.int true) (.int true)) (.int true)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((61, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.record (.record (.int true) (.int true)) (.int true)), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((69, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.int ()))), (.byBorrow, (.int ()))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.int ())))] (.owned (.int ())) [(.int ()), (.unit ()), (.unit ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.int ())), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8),
  (table_4_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgRefEarlyBad

namespace Core0.OgRefLater
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 5 5),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.declare 3 12),
    (.declare 4 13),
    (.borrow .Shared (.Via 0 []) 14),
    (.borrow .Shared (.Owner (1, [])) 15),
    (.openRegion .block 16),
    (.eval (.call 3 [(.lend (.Owner (5, [.Fst]))), (.takeLiteral (.int (2)))]) (.store (.Owner (3, [])) 17)),
    (.fallTo 18),
    (.endChild 19),
    (.fallTo 20),
    (.endChild 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.eval (.call 4 []) (.store (.Owner (4, [])) 23)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.ignore 24)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Via 0 [.Fst, .Fst]) 25)),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd])), (.takeLiteral (.int (1)))]) (.store (.Via 0 [.Snd]) 26)),
    (.declare 6 27),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (4, [])))]))]))]) (.store (.Owner (6, [])) 28)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst, .Fst])) 32)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst, .Snd])) 33)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 34)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 35)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst, .Fst])))) 36),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((16, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((17, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((19, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((21, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((22, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((23, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((24, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((25, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((26, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((27, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), [])),
    (((28, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, [(.record (.record (.int false) (.int false)) (.int false))]), []), (([], []), [])),
    (((30, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.record (.int true) (.int false)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.record (.int true) (.int true)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((37, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((38, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((39, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((40, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((41, [(.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.int ()))), (.byBorrow, (.int ()))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.int ())))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0),
  (table_7_0)]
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

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 3 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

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
  rfl
end Core0.OgRefLater

namespace Core0.OgRefLaterBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 4 5),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.declare 3 12),
    (.borrow .Shared (.Via 0 []) 13),
    (.borrow .Shared (.Owner (1, [])) 14),
    (.openRegion .block 15),
    (.eval (.call 3 [(.lend (.Owner (4, [.Fst]))), (.takeLiteral (.int (2)))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Via 2 [.Fst, .Fst]) 17)),
    (.declare 5 18),
    (.eval (.call 4 [(.lend (.Owner (4, [.Fst]))), (.lend (.Owner (3, [])))]) (.store (.Owner (5, [])) 19)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 21),
    (.declare 0 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst, .Fst])) 23)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst, .Snd])) 24)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 25)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((20, [(.record (.record (.int false) (.int false)) (.int false))]), []), (([], []), [])),
    (((21, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((22, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.record (.int true) (.int false)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.record (.int true) (.int true)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((27, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((28, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((29, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.int ()))), (.byBorrow, (.int ()))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.int ())))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgRefLaterBad

namespace Core0.OgRefParam
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 8 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd])), (.lend (.Via 1 []))])), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Fst]))]))]))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.returnView 0 [.Fst]),
    (.openRegion .block 8),
    (.declare 2 9),
    (.eval (.call 9 [(.lend (.Via 0 []))]) (.test 10 15)),
    (.openRegion .block 11),
    (.declare 1 12),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 13)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 14)),
    (.fallTo 18),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 17)),
    (.fallTo 18),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 20),
    (.declare 4 21),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.declare 1 23),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 24)),
    (.openRegion (.iter 24 24) 25),
    (.eval (.call 6 [(.lend (.Via 0 [.Snd, .Fst]))]) (.test 26 30)),
    (.openRegion .block 27),
    (.eval (.call 10 [(.lend (.Owner (1, []))), (.takeExpr (.call 2 [(.lend (.Owner (4, [])))]))]) (.store (.Owner (1, [])) 28)),
    (.fallTo 29),
    (.continueLoop),
    (.fallTo 31),
    (.declare 3 32),
    (.eval (.call 7 [(.takeExpr (.call 11 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 33)),
    (.declare 5 34),
    (.declare 7 35),
    (.declare 6 36),
    (.borrow .Shared (.Via 0 []) 37),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 38)),
    (.eval (.call 0 [(.lend (.Via 1 [])), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 39)),
    (.endChild 40),
    (.fallTo 41),
    (.eval (.atom (.move (7, []))) (.store (.Owner (5, [])) 42)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.declare 0 45),
    (.eval (.call 12 []) (.store (.Owner (0, [])) 46)),
    (.eval (.call 13 [(.lend (.Owner (0, []))), (.takeExpr (.call 12 []))]) (.ignore 47)),
    (.declare 1 48),
    (.eval (.call 12 []) (.store (.Owner (1, [])) 49)),
    (.eval (.call 14 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (0)) (.record (.int (5)) (.unit ()))))]) (.ignore 50)),
    (.eval (.call 14 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1)) (.record (.int (0)) (.unit ()))))]) (.ignore 51)),
    (.declare 2 52),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Fst])) 53)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 54)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [.Snd, .Snd])) 55)),
    (.declare 3 56),
    (.eval (.call 3 [(.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 57)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (2, [.Snd, .Snd])) 58)),
    (.perform (.inspect (.copyInt (.Owner (2, [.Snd, .Snd])))) 59),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((17, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.unit false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.int false) (.unit false))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((19, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((23, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((24, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((25, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((30, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((31, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((33, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((34, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((35, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((36, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((37, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((38, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((39, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int true), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((40, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((41, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((42, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((43, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((44, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((45, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((51, [(.int true), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int false), (.int true), (.record (.int true) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((59, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((60, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((61, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((62, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((63, [(.int true), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((64, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((65, [(.int false), (.int true)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((66, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_12_0 : List Row8 := [
    (((67, []), []), (([], []), []))]

def table_13_0 : List Row8 := [
    (((68, [(.int false), (.int true)]), []), (([], []), []))]

def table_14_0 : List Row8 := [
    (((69, [(.int false), (.record (.int true) (.record (.int true) (.unit true)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8 ++ table_3_16),
  (table_4_0 ++ table_4_8 ++ table_4_16),
  (table_5_0),
  (table_6_0),
  (table_7_0),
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

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 2 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (by rfl)))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 4 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (by rfl)))))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 2 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (by rfl))))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgRefParam

namespace Core0.OgRefParamBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.ignore 7)),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd])), (.takeLiteral (.int (1)))]) (.store (.Via 0 [.Snd]) 8)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 10),
    (.declare 0 11),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 12)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeExpr (.call 6 []))]) (.ignore 13)),
    (.declare 1 14),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Fst])) 15)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (1, [.Snd])) 16)),
    (.declare 2 17),
    (.borrow .Shared (.Owner (1, [])) 18),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 19)),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 20)),
    (.endChild 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((6, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((9, [(.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int false), (.record (.int true) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((17, [(.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((25, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((26, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((27, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgRefParamBad

namespace Core0.OgRefWatch
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 4 5),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 10)),
    (.declare 5 11),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd, .Fst]))]) (.store (.Owner (5, [])) 12)),
    (.openRegion (.iter 12 12) 13),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (5, [])))]) (.test 14 31)),
    (.openRegion .block 15),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.bindView 16)),
    (.endChild 17),
    (.fallTo 18),
    (.borrow .Shared (.Via 0 []) 19),
    (.borrow .Shared (.Owner (2, [])) 20),
    (.openRegion .block 21),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.fallTo 23),
    (.endChild 24),
    (.fallTo 25),
    (.endChild 26),
    (.fallTo 27),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Snd])), (.takeLiteral (.int (1)))]) (.store (.Via 0 [.Snd, .Snd]) 28)),
    (.fallTo 29),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 30)),
    (.continueLoop),
    (.fallTo 32),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 34),
    (.declare 0 35),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst, .Fst])) 36)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst, .Snd])) 37)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Snd, .Fst])) 38)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd, .Snd])) 39)),
    (.declare 1 40),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (1, [])) 41)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (1, [.Fst])) 42)),
    (.eval (.call 6 []) (.store (.Owner (1, [.Snd])) 43)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd, .Fst]))), (.takeMove (1, []))]) (.ignore 44))]

def code_44 : List Node := [
    (.declare 2 45),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 46)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (2, [.Fst])) 47)),
    (.eval (.call 6 []) (.store (.Owner (2, [.Snd])) 48)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd, .Fst]))), (.takeMove (2, []))]) (.ignore 49)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 50)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 51),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((31, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (2, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((16, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.param 0 [.Snd]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (2, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((21, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((24, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((25, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((26, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((27, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((28, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((29, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((30, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((33, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((34, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((35, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.record (.int true) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((37, [(.record (.record (.int true) (.int true)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((38, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((40, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((41, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((49, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((52, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((53, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((54, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((55, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((56, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.owned (.int ())) [(.int ()), (.int ()), (.unit ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0)]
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
theorem frame_1_30 : segment (rows evidence 1) (check g own ph evidence 1) 30 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (
    OgRows.advance frame_1_30 (by rfl)))))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 4 = true := by rfl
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
  rfl
end Core0.OgRefWatch

namespace Core0.OgRefWatchBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 3 5),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.borrow .Shared (.Via 0 []) 12),
    (.borrow .Shared (.Owner (1, [])) 13),
    (.openRegion .block 14),
    (.eval (.atom (.lit (.int (7)))) (.store (.Via 2 [.Fst, .Fst]) 15)),
    (.eval (.atom (.copyInt (.Owner (3, [.Fst])))) .give),
    (.openRegion .block 17),
    (.declare 0 18),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst, .Fst])) 19)),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst, .Snd])) 20)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 21)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 22))]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((16, [(.record (.record (.int false) (.int false)) (.int false))]), []), (([], []), [])),
    (((17, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.record (.int true) (.int false)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.record (.int true) (.int true)) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.record (.int true) (.int true)) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.int ()))), (.byBorrow, (.int ()))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.int ())))] (.owned (.int ())) [(.int ()), (.unit ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgRefWatchBad
