import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgBranchPartBad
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
    (.declare 3 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 26)),
    (.openRegion .block 20),
    (.perform (.watch 3 (1, [.Snd, .Fst]) []) 21),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (3, [.Fst])) 23)),
    (.perform (.last 3) 24),
    (.perform (.last 3) 25),
    (.fallTo 29),
    (.openRegion .block 27),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [.Fst])) 28)),
    (.fallTo 29),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [.Snd])) 30)),
    (.perform (.last 3) 31),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 33),
    (.declare 0 34),
    (.declare 1 35),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 36)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 37)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 38),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 39),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_44 : List Node := [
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
    (((14, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((15, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((27, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([(3, (.loan (.loc (1, [.Snd, .Fst]))))], [(3, [])]), [])),
    (((28, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int true) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((32, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((33, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((34, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((40, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((41, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((42, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((43, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((44, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((45, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.unit ())))) [(.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.unit ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBranchPartBad

namespace Core0.OgBranchValue
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 6)),
    (.fallTo 20),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 8 13)),
    (.openRegion .block 9),
    (.declare 1 10),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 11)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 12)),
    (.fallTo 20),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst]))) (.store (.Owner (2, [])) 16)),
    (.declare 3 17),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Snd]))) (.store (.Owner (3, [])) 18)),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (3)))]) (.test 23 27)),
    (.openRegion .block 24),
    (.declare 1 25),
    (.eval (.call 6 []) (.store (.Owner (1, [])) 26)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 28),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.test 29 32)),
    (.openRegion .block 30),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 34)),
    (.fallTo 35),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (3)) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (0, [])) 39)),
    (.declare 1 40),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 41)),
    (.declare 2 42),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 43)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 44)]

def code_44 : List Node := [
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 45),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((12, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((21, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((32, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((26, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((30, [(.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((33, [(.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((31, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((36, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false)]), []), (([], []), [])),
    (((37, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((38, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((40, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((44, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((46, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((47, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((48, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((49, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0)]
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

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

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
  rfl
end Core0.OgBranchValue

namespace Core0.OgBranchValueBad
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
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 13 19)),
    (.openRegion .block 14),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 15)),
    (.perform (.touch 2) 16),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 17)),
    (.perform (.last 2) 18),
    (.fallTo 22),
    (.openRegion .block 20),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (4, [])) 21)),
    (.fallTo 22)]

def code_22 : List Node := [
    (.perform (.last 2) 23),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 25),
    (.declare 0 26),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [])) 27)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 28)),
    (.eval (.atom (.lit (.unit ()))) .give),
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
    (((19, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((14, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((20, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((21, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((22, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((23, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.int false)]), []), (([], []), [])),
    (((25, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((30, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((31, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((32, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((33, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgBranchValueBad

namespace Core0.OgBuiltLend
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.move (0, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.call 8 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 2 11),
    (.eval (.call 9 [(.lend (.Via 0 []))]) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 1 14),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 15)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 16)),
    (.fallTo 20),
    (.openRegion .block 18),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 2 23),
    (.declare 3 24),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 25)),
    (.eval (.call 10 [(.lend (.Owner (3, []))), (.lend (.Via 1 [.Fst]))]) (.store (.Owner (2, [])) 26)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 28),
    (.declare 0 29),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 30)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3)))]) (.ignore 31)),
    (.declare 1 32),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (1, [])) 33)),
    (.declare 2 34),
    (.declare 5 35),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (5, [])) 36)),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (5, [.Snd, .Fst])) 37)),
    (.eval (.call 2 [(.lend (.Owner (5, [])))]) (.store (.Owner (2, [])) 38)),
    (.declare 3 39),
    (.declare 6 40),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 41)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (6, [.Fst])) 42)),
    (.eval (.call 0 []) (.store (.Owner (6, [.Snd])) 43)),
    (.eval (.call 1 [(.lend (.Owner (6, [])))]) (.store (.Owner (3, [])) 44))]

def code_44 : List Node := [
    (.declare 4 45),
    (.declare 8 46),
    (.declare 7 47),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (7, [])) 48)),
    (.borrow .Shared (.Owner (0, [])) 49),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (7, [.Fst])) 50)),
    (.eval (.call 0 []) (.store (.Owner (7, [.Snd])) 51)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 52)),
    (.endChild 53),
    (.fallTo 54),
    (.eval (.atom (.move (8, []))) (.store (.Owner (4, [])) 55)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 56),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 57),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 58),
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
    (((5, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((9, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), []), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((19, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.int false) (.unit false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.unit false))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((21, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((22, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((25, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((35, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((43, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_24 : List Row8 := [
    (((51, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((59, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((60, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((61, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((62, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((63, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((64, [(.int false), (.int false)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((65, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 59), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0 ++ table_4_8 ++ table_4_16 ++ table_4_24),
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

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 2 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (by rfl)))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 5 = true := by rfl
theorem frame_4_25 : segment (rows evidence 4) (check g own ph evidence 4) 25 5 = true := by rfl
theorem frame_4_30 : segment (rows evidence 4) (check g own ph evidence 4) 30 2 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (
    OgRows.advance frame_4_25 (
    OgRows.advance frame_4_30 (by rfl)))))))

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
  rfl
end Core0.OgBuiltLend

namespace Core0.OgBuiltLendBad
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
    (.declare 3 9),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 10)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.lend (.Via 1 [.Fst]))]) (.store (.Owner (2, [])) 11)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 0 14),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 15)),
    (.declare 1 16),
    (.declare 3 17),
    (.declare 2 18),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 19)),
    (.borrow .Shared (.Owner (0, [])) 20),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [.Fst])) 21)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd])) 22))]

def code_22 : List Node := [
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 23)),
    (.endChild 24),
    (.fallTo 25),
    (.eval (.atom (.move (3, []))) (.store (.Owner (1, [])) 26)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 27),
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
    (((6, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((12, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((20, [(.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((28, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((30, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((31, [(.int false), (.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((32, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBuiltLendBad

namespace Core0.OgBuiltTake
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.test 4 9)),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (2, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (1, [.Fst])))]) (.store (.Owner (3, [])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (3, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 14),
    (.declare 1 15),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 16)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 18),
    (.declare 0 19),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 20)),
    (.declare 1 21),
    (.eval (.call 7 []) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.declare 2 23),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (2, [])) 24)),
    (.declare 5 25),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.unit ())))))) (.store (.Owner (5, [])) 26)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (5, [.Snd, .Fst, .Fst])) 27)),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (5, [.Snd, .Fst, .Snd])) 28)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 29)),
    (.declare 6 30),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.unit ())))))) (.store (.Owner (6, [])) 31)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [.Snd, .Snd, .Fst])) 32)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 33)),
    (.declare 3 34),
    (.eval (.call 7 []) (.store (.Owner (3, [])) 35)),
    (.declare 4 36),
    (.declare 7 37),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.unit ())))))) (.store (.Owner (7, [])) 38)),
    (.declare 8 39),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (8, [])) 40)),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (7, [.Snd, .Snd, .Fst])) 41)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (8, [.Fst])) 42)),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeLiteral (.int (2)))]) (.store (.Owner (8, [.Snd])) 43)),
    (.eval (.call 0 [(.takeMove (7, [])), (.takeMove (8, []))]) (.store (.Owner (4, [])) 44))]

def code_44 : List Node := [
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 45),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 46)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((11, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.int false), (.int false)]), []), (([], []), [])),
    (((14, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((25, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((33, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((41, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((47, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((48, [(.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((49, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((50, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((51, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((52, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true))))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((53, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ()))))), (.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 51), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (
    OgRows.advance frame_2_25 (by rfl))))))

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
end Core0.OgBuiltTake

namespace Core0.OgBuiltTakeBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 7),
    (.declare 3 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 9)),
    (.declare 0 10),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 11)),
    (.perform (.watch 1 (0, []) []) 12),
    (.declare 2 13),
    (.declare 4 14),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))) (.store (.Owner (4, [])) 15)),
    (.eval (.call 4 []) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 16)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 17)),
    (.eval (.call 1 [(.takeMove (4, []))]) (.store (.Owner (2, [])) 18)),
    (.perform (.touch 1) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), []), (([], []), [])),
    (((5, [(.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((6, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), [])),
    (((7, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_8 : List Row8 := [
    (((14, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((16, [(.int true), (.unit false), (.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_0 : List Row8 := [
    (((22, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgBuiltTakeBad

namespace Core0.OgBuiltTakeMethod
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 8)),
    (.declare 0 9),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 10)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 11)),
    (.declare 1 12),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 13)),
    (.perform (.watch 2 (1, []) []) 14),
    (.declare 4 15),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))) (.store (.Owner (4, [])) 16)),
    (.eval (.call 5 []) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 17)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 18)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 19)),
    (.perform (.touch 2) 20),
    (.perform (.last 2) 21),
    (.perform (.last 2) 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 24),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst])), (.takeMove (1, []))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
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
    (((5, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.record (.int true) (.int true)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((13, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((15, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((16, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((17, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((18, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((19, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((20, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_1_16 : List Row8 := [
    (((21, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, [(.record (.int false) (.int false)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), []), (([], []), [])),
    (((24, [(.record (.int false) (.int false)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((25, [(.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((29, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.unit ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 3 = true := by rfl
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
end Core0.OgBuiltTakeMethod

namespace Core0.OgBuiltTakeMethodBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 5),
    (.declare 3 6),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 7)),
    (.declare 0 8),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst])) 9)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd])) 10)),
    (.declare 1 11),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 12)),
    (.perform (.watch 2 (1, []) []) 13),
    (.declare 4 14),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))) (.store (.Owner (4, [])) 15)),
    (.eval (.call 4 []) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 16)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 17)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 18)),
    (.perform (.touch 2) 19),
    (.perform (.last 2) 20),
    (.perform (.last 2) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst])), (.takeMove (1, []))]) (.ignore 24)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((14, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((15, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((16, [(.record (.int true) (.int true)), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_2_0 : List Row8 := [
    (((22, [(.record (.int false) (.int false)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), []), (([], []), [])),
    (((23, [(.record (.int false) (.int false)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((27, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.unit ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBuiltTakeMethodBad

namespace Core0.OgBuiltTakeMoved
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
    (.eval (.call 1 []) (.store (.Owner (2, [])) 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 12)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 13)),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeMove (4, []))]) (.ignore 14)),
    (.perform (.touch 1) 15),
    (.perform (.last 1) 16),
    (.perform (.last 1) 17),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((18, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgBuiltTakeMoved
