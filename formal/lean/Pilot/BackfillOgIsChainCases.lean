import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgIsChain
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (3)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.unit ())))))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (2)))]) (.store (.Owner (1, [.Snd, .Fst])) 9)),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 10 19)),
    (.openRegion .block 11),
    (.declare 2 12),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd, .Fst])))) (.store (.Owner (2, [])) 13)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.test 14 18)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 15 18)),
    (.openRegion .block 16),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.fallTo 34),
    (.fallTo 19),
    (.openRegion .block 20),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 21 32)),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.perform (.watch 6 (1, [.Snd, .Snd, .Fst]) []) 23),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.test 24 30)),
    (.openRegion .block 25),
    (.perform (.touch 6) 26),
    (.perform (.last 6) 27),
    (.fallTo 28),
    (.perform (.last 6) 29),
    (.fallTo 32),
    (.perform (.last 6) 31),
    (.fallTo 32),
    (.perform (.last 6) 33),
    (.fallTo 34),
    (.perform (.last 6) 35),
    (.declare 4 36),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 37)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 38 48)),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 39 48)),
    (.openRegion .block 40),
    (.declare 5 41),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd, .Fst])))) (.store (.Owner (5, [])) 42)),
    (.eval (.call 5 [(.lend (.Owner (5, []))), (.lend (.Via 0 []))]) (.test 43 47)),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (4, [])) 45)),
    (.fallTo 46),
    (.fallTo 48),
    (.fallTo 48),
    (.perform (.last 6) 49),
    (.eval (.atom (.copyInt (.Owner (4, [])))) .give),
    (.openRegion .block 51),
    (.declare 0 52),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (0, [])) 53)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 54)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((20, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((32, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((18, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), [])),
    (((34, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), [])),
    (((30, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), [])),
    (((35, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((25, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), [])),
    (((31, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((36, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), [])),
    (((37, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((27, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((38, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((48, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((28, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((39, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((49, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((40, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((41, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((42, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((43, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), []))]

def table_1_40 : List Row8 := [
    (((47, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((44, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((45, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((46, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((50, [(.int false)]), []), (([], []), [])),
    (((51, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((52, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((55, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((56, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((57, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))), (.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32 ++ table_1_40),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0)]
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
theorem frame_1_30 : segment (rows evidence 1) (check g own ph evidence 1) 30 5 = true := by rfl
theorem frame_1_35 : segment (rows evidence 1) (check g own ph evidence 1) 35 5 = true := by rfl
theorem frame_1_40 : segment (rows evidence 1) (check g own ph evidence 1) 40 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (
    OgRows.advance frame_1_30 (
    OgRows.advance frame_1_35 (
    OgRows.advance frame_1_40 (by rfl)))))))))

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
  rfl
end Core0.OgIsChain

namespace Core0.OgIsChainBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (0, [])) 7)),
    (.eval (.call 2 []) (.store (.Owner (0, [.Snd, .Fst])) 8)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 9 20)),
    (.openRegion .block 10),
    (.perform (.watch 2 (0, [.Snd, .Fst]) []) 11),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.test 12 18)),
    (.openRegion .block 13),
    (.perform (.touch 2) 14),
    (.perform (.last 2) 15),
    (.fallTo 16),
    (.perform (.last 2) 17),
    (.fallTo 20),
    (.perform (.last 2) 19),
    (.fallTo 20),
    (.perform (.last 2) 21),
    (.perform (.last 2) 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.record (.int false) (.record (.int false) (.unit false))), (.unit false)]), []), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.unit false))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.unit false))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((21, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Fst]))))], [(2, [])]), [])),
    (((22, [(.record (.int true) (.record (.int true) (.unit true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((24, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgIsChainBad

namespace Core0.OgLiteralTemp
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (3, [])) 4)),
    (.eval (.call 3 [(.lend (.Via 2 []))]) (.test 5 8)),
    (.openRegion .block 6),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 7)),
    (.fallTo 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 10)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 11)),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeMove (4, []))]) (.ignore 12)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.call 6 [(.lend (.Via 1 [.Fst])), (.lend (.Via 1 [.Snd]))]) (.store (.Owner (2, [])) 16)),
    (.declare 3 17),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 18)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 19)),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeMove (3, []))]) (.ignore 20)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 0 23),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 24)),
    (.declare 1 25),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 26)),
    (.declare 2 27),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.unit ()) (.int (0))))))) (.store (.Owner (2, [])) 28)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 29)),
    (.declare 3 30),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (3, [])) 31)),
    (.declare 4 32),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.unit ()) (.record (.unit ()) (.int (5))))))) (.store (.Owner (4, [])) 33)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 34)),
    (.declare 5 35),
    (.eval (.atom (.lit (.record (.int (3)) (.int (4))))) (.store (.Owner (5, [])) 36)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 37)),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.ignore 38)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 39),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 40),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 41),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((7, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((14, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((21, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((22, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((29, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int false), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int false) (.record (.unit false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((37, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.int true), (.record (.int true) (.record (.unit true) (.record (.unit true) (.int true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((42, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.int false))))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((43, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((44, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((45, [(.int false), (.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((46, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((47, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.int ())))))] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ())), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.int ())))), (.int ()), (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.int ())))), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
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
end Core0.OgLiteralTemp

namespace Core0.OgLiteralTempBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 1 []))]) (.test 3 6)),
    (.openRegion .block 4),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.ignore 5)),
    (.fallTo 6),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 10)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0)))]) (.ignore 11)),
    (.perform (.watch 2 (0, []) []) 12),
    (.declare 2 13),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.unit ()))))) (.store (.Owner (2, [])) 14)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 15)),
    (.perform (.touch 2) 16),
    (.perform (.last 2) 17),
    (.perform (.last 2) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.unit false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), []), (([], []), [])),
    (((8, [(.int false), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((13, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((14, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_2_0 : List Row8 := [
    (((19, [(.record (.int false) (.record (.unit false) (.unit false)))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((20, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((21, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ())), (.byBorrow, (.record (.int ()) (.record (.unit ()) (.unit ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.record (.int ()) (.record (.unit ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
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
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgLiteralTempBad

namespace Core0.OgLogic
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.ignore 7)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 11)),
    (.declare 0 12),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 3 15),
    (.perform (.touch 1) 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 17)),
    (.perform (.last 1) 18),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 19 22)),
    (.openRegion .block 20),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 21)),
    (.fallTo 22)]

def code_22 : List Node := [
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 23 25)),
    (.openRegion .block 24),
    (.fallTo 25),
    (.perform (.last 1) 26),
    (.perform (.last 1) 27),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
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
    (((8, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_8 : List Row8 := [
    (((16, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((22, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((20, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((23, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((25, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((21, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((24, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((27, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((28, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((29, [(.int true), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((30, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((31, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0),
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
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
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
  rfl
end Core0.OgLogic

namespace Core0.OgLogicBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.ignore 7)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 11)),
    (.declare 0 12),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 3 15),
    (.perform (.touch 1) 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 17)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 18 21)),
    (.openRegion .block 19),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 20)),
    (.fallTo 21),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 22 26))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.perform (.touch 1) 24),
    (.perform (.last 1) 25),
    (.fallTo 26),
    (.perform (.last 1) 27),
    (.perform (.last 1) 28),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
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
    (((8, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_8 : List Row8 := [
    (((16, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((21, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((22, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((23, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_16 : List Row8 := [
    (((27, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((24, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((28, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((25, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((30, [(.int true), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((31, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((32, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16),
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
end Core0.OgLogicBad

namespace Core0.OgLogicCalls
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (3)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (2)))])), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 1 11),
    (.declare 2 12),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 13)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 14 17)),
    (.openRegion .block 15),
    (.eval (.call 1 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 16)),
    (.fallTo 17),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [])) 22))]

def code_22 : List Node := [
    (.declare 1 23),
    (.declare 3 24),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 25)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 29 26)),
    (.openRegion .block 27),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 28)),
    (.fallTo 29),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (1, [])) 30)),
    (.declare 2 31),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 32)),
    (.declare 4 33),
    (.declare 5 34),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 35)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 36 39)),
    (.openRegion .block 37),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 38)),
    (.fallTo 39),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (4, [])) 40)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 44 41)),
    (.openRegion .block 42),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2)))]) (.store (.Owner (4, [])) 43)),
    (.fallTo 44)]

def code_44 : List Node := [
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 45 48)),
    (.openRegion .block 46),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 47)),
    (.fallTo 48),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 49 52)),
    (.openRegion .block 50),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [])) 51)),
    (.fallTo 52),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 53),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 54)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((9, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((18, [(.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((19, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((20, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((26, [(.int true), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int true), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((35, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((45, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_32 : List Row8 := [
    (((50, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((55, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((56, [(.int true), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((57, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24 ++ table_3_32),
  (table_4_0),
  (table_5_0),
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 5 = true := by rfl
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 5 = true := by rfl
theorem frame_3_30 : segment (rows evidence 3) (check g own ph evidence 3) 30 5 = true := by rfl
theorem frame_3_35 : segment (rows evidence 3) (check g own ph evidence 3) 35 1 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (
    OgRows.advance frame_3_25 (
    OgRows.advance frame_3_30 (
    OgRows.advance frame_3_35 (by rfl))))))))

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
end Core0.OgLogicCalls

namespace Core0.OgLoopBreak
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.declare 1 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 9)),
    (.openRegion (.iter 9 9) 10),
    (.openRegion .block 11),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 12)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2)))]) (.test 13 16)),
    (.openRegion .block 14),
    (.perform (.watch 2 (0, []) []) 15),
    (.eval (.atom (.lit (.unit ()))) .leave),
    (.fallTo 17),
    (.continueLoop),
    (.perform (.touch 2) 19),
    (.perform (.last 2) 20),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.perform (.last 2) 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.int false), (.unit false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.int false), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.int false), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int true), (.int false), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((15, [(.int true), (.int true), (.unit false), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((18, [(.int true), (.int true), (.unit false), (.int true), (.unit true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((19, [(.int true), (.int true), (.unit false), (.int true), (.unit true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((20, [(.int true), (.int true), (.unit false), (.int true), (.unit true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.unit false), (.int true), (.unit true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.unit false), (.int true), (.unit true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.unit ()), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, some ((.Owner (4, [])), 18), none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgLoopBreak
