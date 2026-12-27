import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgOwnedSecondBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (1, [.Fst])) 4)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) (.store (.Owner (1, [.Snd])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 13),
    (.declare 4 14),
    (.declare 5 15),
    (.eval (.call 8 [(.takeExpr (.call 6 [(.lend (.Owner (0, [.Snd]))), (.lend (.Owner (2, [.Snd])))])), (.takeExpr (.call 7 [(.takeExpr (.call 4 [(.lend (.Via 1 []))]))]))]) (.store (.Owner (5, [])) 16)),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.lend (.Via 3 []))]) (.store (.Owner (4, [])) 17)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 19),
    (.declare 0 20),
    (.eval (.call 9 []) (.store (.Owner (0, [])) 21)),
    (.declare 2 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 23)),
    (.eval (.call 9 []) (.store (.Owner (2, [.Fst])) 24)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [.Snd])) 25)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeMove (2, []))]) (.ignore 26)),
    (.declare 3 27),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 28)),
    (.eval (.call 9 []) (.store (.Owner (3, [.Fst])) 29)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (3, [.Snd])) 30)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 31)),
    (.declare 1 32),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (1, [])) 33)),
    (.declare 4 34),
    (.declare 5 35),
    (.eval (.call 11 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 36)),
    (.borrow .Shared (.Owner (0, [])) 37),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 38)),
    (.eval (.call 2 [(.takeMove (4, [])), (.lend (.Owner (0, []))), (.takeMove (5, [])), (.lend (.Owner (1, [])))]) (.ignore 39)),
    (.endChild 40),
    (.fallTo 41),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((12, [(.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((13, [(.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((18, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((19, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((26, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((34, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((42, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((43, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((44, [(.int false), (.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((45, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((46, [(.int true), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((47, []), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((48, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((49, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byTake, (.record (.int ()) (.int ()))), (.byBorrow, (.int ())), (.byTake, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_9_0),
  (table_10_0),
  (table_11_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 3 (by rfl)))))
end Core0.OgOwnedSecondBad

namespace Core0.OgPairAlias
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (3, []) []) 7),
    (.perform (.watch 1 (0, []) []) 8),
    (.perform (.alias 2 1) 9),
    (.perform (.watch 1 (3, []) []) 10),
    (.perform (.touch 2) 11),
    (.perform (.last 2) 12),
    (.perform (.touch 1) 13),
    (.perform (.last 1) 14),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 15)),
    (.perform (.last 1) 16),
    (.perform (.last 2) 17),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), [])),
    (((10, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, [])))), (2, (.loan (.loc (0, []))))], [(1, []), (2, [])]), [])),
    (((11, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, [])))), (2, (.loan (.loc (0, []))))], [(1, []), (2, [])]), [])),
    (((12, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((14, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((17, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((18, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (by rfl))))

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
end Core0.OgPairAlias

namespace Core0.OgPairArgument
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 5 []) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 11),
    (.declare 0 12),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 13)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 14)),
    (.declare 1 15),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 16)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 17)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((8, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((10, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((18, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((19, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((20, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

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
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_2) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairArgument

namespace Core0.OgPairArgumentBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 5 []) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 11),
    (.declare 0 12),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 13)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 14)),
    (.declare 1 15),
    (.borrow .Shared (.Owner (0, [])) 16),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 17)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 18)),
    (.endChild 19),
    (.fallTo 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((8, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((10, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((21, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((22, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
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
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgPairArgumentBad

namespace Core0.OgPairArgumentClosure
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 6)),
    (.perform (.watchMut 4 (0, []) []) 7),
    (.borrow .Shared (.Owner (1, [])) 8),
    (.perform (.lastMut 4) 9),
    (.openRegion .block 10),
    (.declare 2 11),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 12)),
    (.openRegion .block 13),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 14)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.ignore 15)),
    (.fallTo 16),
    (.fallTo 17),
    (.endChild 18),
    (.fallTo 19),
    (.perform (.watchMut 4 (0, []) []) 20),
    (.perform (.lastMut 4) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.unit false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 4 (0, []) [])])),
    (((8, [(.int true), (.int true), (.int false), (.unit false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 4 (0, []) [])]))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int true), (.int false), (.unit false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int true), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((17, [(.int true), (.int true), (.int false), (.unit false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int true), (.int false), (.unit false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 4 (0, []) [])])),
    (((21, [(.int true), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((22, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 1 = true := by rfl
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
end Core0.OgPairArgumentClosure

namespace Core0.OgPairArgumentClosureBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 3 (0, []) []) 5),
    (.borrow .Shared (.Owner (0, [])) 6),
    (.perform (.lastMut 3) 7),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.copyInt (.Owner (0, [])))) (.store (.Owner (1, [])) 10)),
    (.openRegion .block 11),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 12)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.ignore 13)),
    (.fallTo 14),
    (.fallTo 15),
    (.endChild 16),
    (.fallTo 17),
    (.perform (.watchMut 3 (0, []) []) 18),
    (.perform (.lastMut 3) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_1_0 : List Row8 := [
    (((20, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((21, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgPairArgumentClosureBad

namespace Core0.OgPairArgumentTake
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst])))]) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 0 13),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 14)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 15)),
    (.declare 1 16),
    (.eval (.call 5 []) (.store (.Owner (1, [.Fst])) 17)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [.Snd])) 18)),
    (.declare 2 19),
    (.borrow .Shared (.Owner (0, [])) 20),
    (.eval (.call 1 [(.takeMove (1, []))]) (.store (.Owner (2, [])) 21)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 22))]

def code_22 : List Node := [
    (.endChild 23),
    (.fallTo 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.record (.int true) (.int true)), (.int false)]), []), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((11, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.int true)), (.record (.int true) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((19, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((27, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27)]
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
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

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
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_2) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairArgumentTake

namespace Core0.OgPairArgumentTakeBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst])))]) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 0 13),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 14)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 15)),
    (.declare 1 16),
    (.borrow .Shared (.Owner (0, [])) 17),
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 18)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 19)),
    (.endChild 20),
    (.fallTo 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.record (.int true) (.int true)), (.int false)]), []), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((11, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((22, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((23, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((24, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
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
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgPairArgumentTakeBad

namespace Core0.OgPairBackEdge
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
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (4, [])) 11)),
    (.openRegion (.iter 11 11) 12),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 13 18)),
    (.openRegion .block 14),
    (.perform (.touch 1) 15),
    (.fallTo 16),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 17)),
    (.continueLoop),
    (.fallTo 19),
    (.perform (.last 1) 20),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.perform (.last 1) 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((12, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((14, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_16 : List Row8 := [
    (((15, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((20, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((21, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((22, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairBackEdge

namespace Core0.OgPairBackEdgeBad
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
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (4, [])) 11)),
    (.openRegion (.iter 11 11) 12),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 13 19)),
    (.openRegion .block 14),
    (.perform (.touch 1) 15),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 16)),
    (.fallTo 17),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 18)),
    (.continueLoop),
    (.fallTo 20),
    (.perform (.last 1) 21),
    (.perform (.last 1) 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((12, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((14, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((20, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_16 : List Row8 := [
    (((15, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((21, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgPairBackEdgeBad
