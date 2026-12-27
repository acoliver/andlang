import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgBindingLend
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst]))]) (.test 8 11)),
    (.openRegion .block 9),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst, .Snd, .Fst]))]) (.store (.Owner (2, [])) 10)),
    (.fallTo 14),
    (.openRegion .block 12),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 13)),
    (.fallTo 14),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 0 17),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (0, [.Fst])) 18)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst, .Snd, .Fst])) 19)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 20)),
    (.declare 1 21),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst])))]) (.test 23 34)),
    (.openRegion .block 24),
    (.perform (.watch 8 (0, [.Fst, .Snd, .Fst]) []) 25),
    (.declare 3 26),
    (.eval (.call 0 [(.lend (.Owner (0, [.Fst, .Snd, .Fst])))]) (.store (.Owner (3, [])) 27)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 28)),
    (.declare 4 29),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst, .Snd, .Fst])))]) (.store (.Owner (4, [])) 30)),
    (.perform (.last 8) 31),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 32),
    (.perform (.last 8) 33),
    (.fallTo 36),
    (.openRegion .block 35),
    (.fallTo 36),
    (.perform (.last 8) 37),
    (.perform (.watch 9 (0, [.Fst]) []) 38),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst])))]) (.test 39 45)),
    (.openRegion .block 40),
    (.perform (.watch 10 (0, [.Fst, .Snd, .Fst]) []) 41),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeExpr (.call 0 [(.lend (.Owner (0, [.Fst, .Snd, .Fst])))]))]) (.store (.Owner (1, [])) 42)),
    (.perform (.last 10) 43),
    (.perform (.last 10) 44)]

def code_44 : List Node := [
    (.fallTo 45),
    (.perform (.last 9) 46),
    (.perform (.last 10) 47),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (0, [.Snd])) 48)),
    (.declare 7 49),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (7, [])) 50)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 51),
    (.perform (.inspect (.copyInt (.Owner (7, [])))) 52),
    (.perform (.last 8) 53),
    (.perform (.last 9) 54),
    (.perform (.last 10) 55),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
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
    (((5, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int false)]), []), (([], []), [])),
    (((6, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((13, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((15, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), []), (([], []), [])),
    (((16, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int false)), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((23, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), [])),
    (((36, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), [])),
    (((37, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((27, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int true), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), [])),
    (((38, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), [])),
    (((28, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int true), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), [])),
    (((39, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), [])),
    (((45, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), [])),
    (((29, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int true), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), [])),
    (((40, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), [])),
    (((46, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((30, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int true), (.int true), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), [])),
    (((41, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst])))), (10, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(10, []), (9, [])]), [])),
    (((47, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int true), (.int true), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst])))), (10, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(10, []), (9, [])]), [])),
    (((48, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int true), (.int true), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), []))]

def table_2_32 : List Row8 := [
    (((49, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int true), (.int true), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), [])),
    (((50, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_40 : List Row8 := [
    (((55, [(.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((56, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((57, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((58, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((59, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((60, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((61, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.record (.int ()) (.record (.int ()) (.unit ()))) (.int ())))] (.owned (.int ())) [(.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.record (.int ()) (.unit ()))) (.int ())), (.int ()), (.unit ()), (.int ()), (.int ()), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 59), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32 ++ table_2_40),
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

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 5 = true := by rfl
theorem frame_2_40 : segment (rows evidence 2) (check g own ph evidence 2) 40 1 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (
    OgRows.advance frame_2_25 (
    OgRows.advance frame_2_30 (
    OgRows.advance frame_2_35 (
    OgRows.advance frame_2_40 (by rfl)))))))))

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
  rfl
end Core0.OgBindingLend

namespace Core0.OgBindingLendBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Via 0 []) 7)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 9),
    (.declare 0 10),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 11)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd, .Snd])) 12)),
    (.eval (.call 6 [(.lend (.Owner (0, [])))]) (.test 13 23)),
    (.openRegion .block 14),
    (.perform (.watch 3 (0, [.Snd, .Snd]) []) 15),
    (.declare 2 16),
    (.eval (.call 0 [(.lend (.Owner (0, [.Snd, .Snd])))]) (.store (.Owner (2, [])) 17)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 18)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 19),
    (.eval (.call 0 [(.lend (.Owner (0, [.Snd, .Snd])))]) (.ignore 20)),
    (.perform (.last 3) 21),
    (.perform (.last 3) 22)]

def code_22 : List Node := [
    (.fallTo 23),
    (.perform (.last 3) 24),
    (.perform (.last 3) 25),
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
    (((5, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((6, [(.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((8, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.int false)]), []), (([], []), [])),
    (((9, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((24, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), [])),
    (((25, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), [])),
    (((17, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), []))]

def table_3_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((29, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBindingLendBad

namespace Core0.OgBindingLoopBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 4)),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd])) 7)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 8 26)),
    (.openRegion .block 9),
    (.perform (.watch 4 (0, [.Snd, .Snd]) []) 10),
    (.perform (.watch 5 (0, [.Snd, .Snd]) []) 11),
    (.perform (.last 4) 12),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 6 (0, [.Snd, .Snd]) []) 14),
    (.openRegion (.iter 14 14) 15),
    (.perform (.touch 6) 16),
    (.eval (.call 3 [(.lend (.Owner (0, [.Snd, .Snd])))]) (.test 17 21)),
    (.openRegion .block 18),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 19),
    (.fallTo 20),
    (.continueLoop),
    (.perform (.last 6) 22)]

def code_22 : List Node := [
    (.fallTo 23),
    (.perform (.last 5) 24),
    (.perform (.last 4) 25),
    (.fallTo 26),
    (.perform (.last 4) 27),
    (.perform (.last 5) 28),
    (.perform (.last 4) 29),
    (.perform (.last 5) 30),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((26, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((27, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Snd]))))], [(4, [])]), [])),
    (((28, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd]))))], [(5, []), (4, [])]), [])),
    (((29, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([(5, (.loan (.loc (0, [.Snd, .Snd]))))], [(5, [])]), []))]

def table_0_16 : List Row8 := [
    (((30, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((31, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((32, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((33, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.unit ()), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBindingLoopBad

namespace Core0.OgBindingStoreBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (0, [])) 8)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Snd, .Fst])) 9)),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 10 17)),
    (.openRegion .block 11),
    (.perform (.watch 2 (0, [.Snd, .Fst]) []) 12),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (0, [])) 13)),
    (.eval (.call 0 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 14)),
    (.perform (.last 2) 15),
    (.perform (.last 2) 16),
    (.fallTo 19),
    (.openRegion .block 18),
    (.fallTo 19),
    (.perform (.last 2) 20),
    (.perform (.last 2) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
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
    (((5, [(.record (.int false) (.record (.int false) (.unit false))), (.unit false)]), []), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.unit false))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.unit false))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((18, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Fst]))))], [(2, [])]), [])),
    (((19, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((25, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBindingStoreBad

namespace Core0.OgBindingValue
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 6 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 21)),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (2, [])) 7)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 8 17)),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.copyInt (.Via 1 [.Snd, .Fst]))) (.store (.Owner (3, [])) 11)),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (6, [])) 14)),
    (.fallTo 15),
    (.fallTo 20),
    (.fallTo 17),
    (.openRegion .block 18),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 19)),
    (.fallTo 20),
    (.fallTo 38),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 4 23),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd]))) (.store (.Owner (4, [])) 24)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 25 34)),
    (.openRegion .block 26),
    (.declare 5 27),
    (.eval (.atom (.copyInt (.Via 1 [.Snd, .Snd]))) (.store (.Owner (5, [])) 28)),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.test 29 33)),
    (.openRegion .block 30),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (6, [])) 31)),
    (.fallTo 32),
    (.fallTo 37),
    (.fallTo 34),
    (.openRegion .block 35),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 36)),
    (.fallTo 37),
    (.fallTo 38),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 40),
    (.declare 2 41),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 42 49)),
    (.openRegion .block 43),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Fst]))])), (.takeLiteral (.int (0)))]) (.test 44 48))]

def code_44 : List Node := [
    (.openRegion .block 45),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 46)),
    (.fallTo 47),
    (.fallTo 52),
    (.fallTo 49),
    (.openRegion .block 50),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 51)),
    (.fallTo 52),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (0, [])) 56)),
    (.eval (.call 7 []) (.store (.Owner (0, [.Snd, .Fst])) 57)),
    (.declare 1 58),
    (.declare 4 59),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (1)) (.int (0)))))) (.store (.Owner (4, [])) 60)),
    (.declare 5 61),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (1)) (.int (0)))))) (.store (.Owner (5, [])) 62)),
    (.eval (.call 0 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (1, [])) 63)),
    (.declare 6 64),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (6, [])) 65)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.test 66 69))]

def code_66 : List Node := [
    (.openRegion .block 67),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (6, [])) 68)),
    (.fallTo 69),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (1, [])) 70)),
    (.declare 3 71),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 72 83)),
    (.openRegion .block 73),
    (.perform (.watch 4 (0, [.Snd, .Fst]) []) 74),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (0, [.Snd, .Fst])))])), (.takeLiteral (.int (2)))]) (.test 75 81)),
    (.perform (.last 4) 76),
    (.openRegion .block 77),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 78)),
    (.fallTo 79),
    (.perform (.last 4) 80),
    (.fallTo 86),
    (.perform (.last 4) 82),
    (.fallTo 83),
    (.openRegion .block 84),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 85)),
    (.fallTo 86),
    (.perform (.last 4) 87),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 88)]

def code_88 : List Node := [
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 89),
    (.perform (.last 4) 90),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((23, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((24, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((25, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((34, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((18, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((35, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((36, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((20, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((37, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((38, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((33, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_32 : List Row8 := [
    (((13, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((30, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((31, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((39, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), []), (([], []), [])),
    (((40, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((41, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((42, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((49, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((43, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((50, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((44, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((48, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((51, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((45, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((52, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((46, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((47, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((53, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((54, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((55, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.record (.int true) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((57, [(.record (.int true) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((58, [(.record (.int true) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.record (.int true) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.record (.int true) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((61, [(.record (.int true) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.record (.int true) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((69, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((70, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((71, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((72, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((83, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((73, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((84, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((74, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst]))))], [(4, [])]), []))]

def table_2_24 : List Row8 := [
    (((85, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((75, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst]))))], [(4, [])]), [])),
    (((81, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst]))))], [(4, [])]), [])),
    (((86, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((76, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((82, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((87, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((77, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_32 : List Row8 := [
    (((88, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((78, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((89, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((79, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((90, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((80, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((91, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((92, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((93, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((94, [(.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((95, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [(.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.unit ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 91), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 92), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 93), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 94), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 95)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24 ++ table_0_32),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32),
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
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 5 = true := by rfl
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 5 = true := by rfl
theorem frame_0_30 : segment (rows evidence 0) (check g own ph evidence 0) 30 5 = true := by rfl
theorem frame_0_35 : segment (rows evidence 0) (check g own ph evidence 0) 35 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (
    OgRows.advance frame_0_25 (
    OgRows.advance frame_0_30 (
    OgRows.advance frame_0_35 (by rfl))))))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 3 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (
    OgRows.advance frame_2_25 (
    OgRows.advance frame_2_30 (
    OgRows.advance frame_2_35 (by rfl))))))))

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
    by rfl))))))))
end Core0.OgBindingValue

namespace Core0.OgBindingValueBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (0, [])) 7)),
    (.eval (.call 2 []) (.store (.Owner (0, [.Snd, .Fst])) 8)),
    (.declare 2 9),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 10 22)),
    (.openRegion .block 11),
    (.perform (.watch 3 (0, [.Snd, .Fst]) []) 12),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.test 13 20)),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Owner (0, [.Snd, .Fst])))])), (.takeLiteral (.int (2)))]) (.test 14 20)),
    (.perform (.last 3) 15),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 17)),
    (.fallTo 18),
    (.perform (.last 3) 19),
    (.fallTo 25),
    (.perform (.last 3) 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 24)),
    (.fallTo 25),
    (.perform (.last 3) 26),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 27),
    (.perform (.last 3) 28),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), []), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Fst]))))], [(3, [])]), [])),
    (((24, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((30, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((31, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((32, [(.int true), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.int ()))), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBindingValueBad

namespace Core0.OgBoxContents
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 9)),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Fst]))])), (.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Snd]))]))]) (.store (.Owner (4, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 14),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 16),
    (.declare 2 17),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [.Fst])) 19)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd])) 20)),
    (.eval (.call 8 [(.takeMove (2, []))]) (.store (.Via 0 []) 21)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.declare 0 24),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 25)),
    (.eval (.call 9 [(.takeLiteral (.record (.int (0)) (.record (.int (1)) (.record (.int (0)) (.int (0))))))]) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 26)),
    (.eval (.call 9 [(.takeLiteral (.record (.int (0)) (.record (.int (2)) (.record (.int (0)) (.int (0))))))]) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 27)),
    (.declare 1 28),
    (.declare 3 29),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 30)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [.Fst])) 31)),
    (.eval (.call 7 []) (.store (.Owner (3, [.Snd])) 32)),
    (.eval (.call 8 [(.takeMove (3, []))]) (.store (.Owner (1, [])) 33)),
    (.declare 2 34),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 35)),
    (.declare 4 36),
    (.eval (.call 10 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (4, [])) 37)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 38)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 39)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 40),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.ignore 41)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((11, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((14, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((15, [(.int false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((16, [(.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((22, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((23, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((30, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((38, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((42, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((43, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((44, [(.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((45, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((46, [(.record (.int true) (.int true))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((47, [(.record (.int true) (.record (.int true) (.record (.int true) (.int true))))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((48, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [(.int ()), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byTake, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8 ++ table_3_16),
  (table_4_0),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 2 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (by rfl))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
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
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgBoxContents

namespace Core0.OgBoxContentsBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 4),
    (.declare 4 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 6)),
    (.declare 0 7),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 8)),
    (.declare 1 9),
    (.declare 5 10),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 11)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (5, [.Fst])) 12)),
    (.eval (.call 2 []) (.store (.Owner (5, [.Snd])) 13)),
    (.eval (.call 3 [(.takeMove (5, []))]) (.store (.Owner (1, [])) 14)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 15)),
    (.declare 2 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 17)),
    (.perform (.watch 4 (0, []) []) 18),
    (.openRegion (.iter 18 18) 19),
    (.perform (.touch 4) 20),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 21 26)),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 5 [(.lend (.Owner (4, [])))]))]) (.store (.Owner (2, [])) 23)),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.ignore 24)),
    (.fallTo 25),
    (.continueLoop),
    (.perform (.last 4) 27),
    (.fallTo 28),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 29),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((9, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.int true), (.int true), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((15, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.int true), (.int false), (.int false), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), []))]

def table_1_16 : List Row8 := [
    (((19, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((20, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((21, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((26, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((22, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((27, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((28, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((29, [(.int true), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((30, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((31, [(.record (.int true) (.int true))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((32, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((33, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((34, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((35, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.unit ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgBoxContentsBad

namespace Core0.OgBoxField
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 7)),
    (.declare 1 8),
    (.eval (.call 3 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 9)),
    (.perform (.watch 3 (1, []) []) 10),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 11)),
    (.perform (.touch 3) 12),
    (.perform (.last 3) 13),
    (.perform (.last 3) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.record (.int false) (.int false)), (.int false), (.unit false)]), []), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), []))]

def table_2_0 : List Row8 := [
    (((15, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((16, [(.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgBoxField

namespace Core0.OgBranchLiveBad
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
    (.declare 4 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 31)),
    (.openRegion .block 20),
    (.perform (.watch 4 (1, [.Snd, .Fst]) []) 21),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 3 23),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (3, [])) 24)),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (1, [])) 25)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [.Fst])) 26)),
    (.fallTo 27),
    (.eval (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]) (.store (.Owner (4, [.Snd])) 28)),
    (.perform (.last 4) 29),
    (.perform (.last 4) 30),
    (.fallTo 34),
    (.openRegion .block 32),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 33)),
    (.fallTo 34),
    (.perform (.last 4) 35),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.declare 1 39),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 40)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 41)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 42),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 43),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_44 : List Node := [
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
    (((14, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((15, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((32, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), [])),
    (((33, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), [])),
    (((34, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), [])),
    (((35, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), []))]

def table_2_0 : List Row8 := [
    (((36, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((37, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((38, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((44, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((45, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((46, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((47, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((48, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((49, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.unit ())))) [(.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.unit ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBranchLiveBad
