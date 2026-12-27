import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgComputedIndexBad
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
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 9)),
    (.perform (.watch 2 (0, []) []) 10),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 11)),
    (.perform (.touch 2) 12),
    (.perform (.last 2) 13),
    (.perform (.last 2) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int true), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int true), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_1_0 : List Row8 := [
    (((15, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((16, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((17, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgComputedIndexBad

namespace Core0.OgContinue
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 10 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (10, [])) 4)),
    (.declare 11 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (11, [])) 6)),
    (.declare 2 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 10 17)),
    (.openRegion .block 11),
    (.eval (.call 4 [(.lend (.Owner (10, []))), (.lend (.Via 1 []))]) (.test 12 14)),
    (.openRegion .block 13),
    (.continueLoop),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (10, [])))]) (.store (.Owner (2, [])) 15)),
    (.fallTo 16),
    (.continueLoop),
    (.fallTo 18),
    (.declare 4 19),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 20)),
    (.openRegion (.iter 20 20) 21),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 22 31))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.call 5 [(.lend (.Owner (4, []))), (.takeLiteral (.int (0)))]) (.test 24 27)),
    (.openRegion .block 25),
    (.eval (.call 5 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (4, [])) 26)),
    (.continueLoop),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (11, [])))]) (.store (.Owner (2, [])) 28)),
    (.fallTo 29),
    (.eval (.call 5 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (4, [])) 30)),
    (.continueLoop),
    (.fallTo 32),
    (.declare 6 33),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 34)),
    (.openRegion (.iter 34 34) 35),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.takeLiteral (.int (3)))]) (.test 36 44)),
    (.openRegion .block 37),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (6, [])) 38)),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.takeLiteral (.int (2)))]) (.test 39 41)),
    (.openRegion .block 40),
    (.continueLoop),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 42)),
    (.fallTo 43),
    (.continueLoop)]

def code_44 : List Node := [
    (.fallTo 45),
    (.declare 7 46),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (7, [])) 47)),
    (.declare 12 48),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (12, [])) 49)),
    (.openRegion (.iter 49 49) 50),
    (.eval (.call 4 [(.lend (.Owner (7, []))), (.lend (.Owner (12, [])))]) (.test 51 60)),
    (.openRegion .block 52),
    (.eval (.call 5 [(.lend (.Owner (7, []))), (.takeLiteral (.int (1)))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.call 5 [(.lend (.Owner (7, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (7, [])) 55)),
    (.continueLoop),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (2, [])) 57)),
    (.fallTo 58),
    (.eval (.call 5 [(.lend (.Owner (7, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (7, [])) 59)),
    (.continueLoop),
    (.fallTo 61),
    (.declare 8 62),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (8, [])) 63)),
    (.declare 9 64),
    (.openRegion (.iter 64 64) 65),
    (.openRegion .block 66)]

def code_66 : List Node := [
    (.eval (.call 5 [(.lend (.Owner (8, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (8, [])) 67)),
    (.eval (.call 5 [(.lend (.Owner (8, []))), (.takeLiteral (.int (3)))]) (.test 68 70)),
    (.openRegion .block 69),
    (.continueLoop),
    (.eval (.atom (.copyInt (.Owner (8, [])))) (.store (.Owner (9, [])) 71)),
    (.eval (.atom (.lit (.unit ()))) .leave),
    (.declare 14 73),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (9, [])))]) (.store (.Owner (14, [])) 74)),
    (.eval (.atom (.move (14, []))) .give),
    (.openRegion .block 76),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 77 80)),
    (.openRegion .block 78),
    (.perform (.inspect (.copyInt (.Via 0 []))) 79),
    (.perform (.raise) 80),
    (.eval (.atom (.copyInt (.Via 0 []))) .give),
    (.openRegion .block 82),
    (.declare 0 83),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 84)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 85)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (9)))]) (.ignore 86)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2)))]) (.ignore 87)),
    (.declare 1 88)]

def code_88 : List Node := [
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (1, [])) 89)),
    (.declare 2 90),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 91)),
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.ignore 92)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 10)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 10)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((13, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((31, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((32, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((33, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_32 : List Row8 := [
    (((29, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((30, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((44, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((45, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((38, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_40 : List Row8 := [
    (((46, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((39, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((47, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((40, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((42, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((48, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((43, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int true), (.int true), (.int false), (.unit false), (.int false)]), [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_48 : List Row8 := [
    (((49, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((50, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((51, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((60, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((52, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((61, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((53, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((56, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_56 : List Row8 := [
    (((62, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((54, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((57, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((63, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((55, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((58, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((64, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((59, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_64 : List Row8 := [
    (((65, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((66, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((67, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((68, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((70, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((69, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((71, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((72, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.unit true), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_0_72 : List Row8 := [
    (((73, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.unit true), (.int false)]), [((.lOpen .block), [(.retireLocal 14), (.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), [])),
    (((74, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.unit true), (.int true)]), [((.lOpen .block), [(.retireLocal 14), (.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((75, [(.int false)]), []), (([], []), [])),
    (((76, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((77, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((80, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((78, [(.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((79, [(.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((81, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((82, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((83, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((84, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((85, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((86, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((87, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((88, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((89, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((90, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((91, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((92, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((93, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((94, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((95, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((96, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((97, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 81), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 93), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 94), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 95), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 96), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 97)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, some ((.Owner (13, [])), 72), none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24 ++ table_0_32 ++ table_0_40 ++ table_0_48 ++ table_0_56 ++ table_0_64 ++ table_0_72),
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

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 5 = true := by rfl
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 5 = true := by rfl
theorem frame_0_30 : segment (rows evidence 0) (check g own ph evidence 0) 30 5 = true := by rfl
theorem frame_0_35 : segment (rows evidence 0) (check g own ph evidence 0) 35 5 = true := by rfl
theorem frame_0_40 : segment (rows evidence 0) (check g own ph evidence 0) 40 5 = true := by rfl
theorem frame_0_45 : segment (rows evidence 0) (check g own ph evidence 0) 45 5 = true := by rfl
theorem frame_0_50 : segment (rows evidence 0) (check g own ph evidence 0) 50 5 = true := by rfl
theorem frame_0_55 : segment (rows evidence 0) (check g own ph evidence 0) 55 5 = true := by rfl
theorem frame_0_60 : segment (rows evidence 0) (check g own ph evidence 0) 60 5 = true := by rfl
theorem frame_0_65 : segment (rows evidence 0) (check g own ph evidence 0) 65 5 = true := by rfl
theorem frame_0_70 : segment (rows evidence 0) (check g own ph evidence 0) 70 4 = true := by rfl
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
    OgRows.advance frame_0_45 (
    OgRows.advance frame_0_50 (
    OgRows.advance frame_0_55 (
    OgRows.advance frame_0_60 (
    OgRows.advance frame_0_65 (
    OgRows.advance frame_0_70 (by rfl)))))))))))))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 2 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (by rfl)))

-- The callback scan uses the same complete table as the node checks.
private theorem callbacks_0 : GraphApply.rowsCb g ifc own ph none (rows evidence 0) = true := by
  unfold GraphApply.rowsCb
  refine cut 12 (by rfl) ?_
  refine cut 12 (by rfl) ?_
  refine cut 12 (by rfl) ?_
  refine cut 12 (by rfl) ?_
  refine cut 12 (by rfl) ?_
  refine cut 12 (by rfl) ?_
  rfl

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_0) callbacks_0) (by rfl)

theorem function_1 :
    (((List.zip g.functions evidence).drop 1).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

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
end Core0.OgContinue

namespace Core0.OgContinueBad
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
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 9)),
    (.openRegion (.iter 9 9) 10),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (3)))]) (.test 11 25)),
    (.openRegion .block 12),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 13)),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (2)))]) (.test 14 18)),
    (.openRegion .block 15),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 16)),
    (.perform (.touch 1) 17),
    (.fallTo 18),
    (.perform (.watch 1 (0, []) []) 19),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (5)))]) (.test 20 22)),
    (.openRegion .block 21),
    (.continueLoop)]

def code_22 : List Node := [
    (.perform (.watch 1 (3, []) []) 23),
    (.fallTo 24),
    (.continueLoop),
    (.fallTo 26),
    (.perform (.touch 1) 27),
    (.perform (.last 1) 28),
    (.perform (.last 1) 29),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((25, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((12, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((27, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), []))]

def table_0_16 : List Row8 := [
    (((14, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((28, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((29, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((20, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_24 : List Row8 := [
    (((22, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((21, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((23, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((9, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((24, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_32 : List Row8 := [
    (((25, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((12, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((27, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((14, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((30, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((31, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((32, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24 ++ table_0_32),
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
end Core0.OgContinueBad

namespace Core0.OgCopyArrayBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (7)))) (.store (.Owner (1, [])) 4)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 5),
    (.eval (.atom (.move (1, []))) (.store (.Via 0 []) 6)),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 10)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 2 []))]) (.store (.Via 0 []) 11)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 13),
    (.declare 2 14),
    (.borrow .Shared (.Via 1 []) 15),
    (.eval (.call 0 [(.lend (.Via 2 []))]) (.store (.Owner (2, [])) 16)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Via 2 [])), (.lend (.Owner (2, [])))]) (.ignore 17)),
    (.endChild 18),
    (.fallTo 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((12, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((20, []), []), (([], []), [])),
    (((21, []), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((22, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byMut, (.int ())), (.byMut, (.int ()))] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgCopyArrayBad

namespace Core0.OgCopyLend
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (0, [.Fst, .Fst])) 4)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (0, [.Fst, .Snd])) 5)),
    (.eval (.call 3 []) (.store (.Owner (0, [.Snd, .Fst])) 6)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd, .Snd])) 7)),
    (.declare 1 8),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [])) 9)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 10)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 11),
    (.eval (.call 4 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 12)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 14),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 4 [(.lend (.Via 1 []))]))]) (.ignore 15)),
    (.eval (.call 6 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 6 [(.lend (.Via 3 [])), (.takeExpr (.call 4 [(.lend (.Via 2 []))]))]))]) (.store (.Via 0 [.Snd, .Snd]) 16)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 18),
    (.declare 2 19),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 20)),
    (.declare 3 21),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 22))]

def code_22 : List Node := [
    (.declare 4 23),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 24)),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Fst]))) (.store (.Owner (3, [])) 25)),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (4, [])) 26)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (2, []))), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 27)),
    (.declare 5 28),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 29)),
    (.declare 6 30),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 31)),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Fst]))) (.store (.Owner (5, [])) 32)),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Snd]))) (.store (.Owner (6, [])) 33)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (2, []))), (.lend (.Owner (5, []))), (.lend (.Owner (6, [])))]) (.ignore 34)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.record (.int true) (.int false)) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.record (.int true) (.int true)) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((21, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((22, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((23, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((24, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((25, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((26, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((27, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((28, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((29, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((30, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((31, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((32, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((33, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((34, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((35, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((37, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((38, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0)]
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
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 3 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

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
  rfl
end Core0.OgCopyLend

namespace Core0.OgCopyLendBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) .give),
    (.openRegion .block 4),
    (.declare 3 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 6)),
    (.declare 2 7),
    (.eval (.call 0 [(.takeMove (1, []))]) (.store (.Owner (2, [])) 8)),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 10)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (4, [])) 11)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 12)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (0, [.Fst, .Fst])) 16)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (0, [.Fst, .Snd])) 17)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Snd, .Fst])) 18)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd, .Snd])) 19)),
    (.declare 1 20),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (1, [])) 21)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 22))]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 24),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 6 [(.lend (.Via 1 []))]))]) (.ignore 25)),
    (.eval (.call 7 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 6 [(.lend (.Via 2 []))]))]) (.store (.Via 0 [.Snd, .Snd]) 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int true) (.int true))]), []), (([], []), [])),
    (((2, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((13, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.record (.int true) (.int false)) (.record (.int false) (.int false))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.record (.int true) (.int true)) (.record (.int false) (.int false))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int false))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((21, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), []), (([], []), [])),
    (((24, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((25, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((28, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((30, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30)]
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
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgCopyLendBad

namespace Core0.OgCopyParts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 9)),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.call 2 [(.lend (.Via 0 [.Snd, .Fst]))]) (.store (.Owner (1, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (1, [.Fst]))), (.lend (.Owner (1, [.Snd])))]) (.store (.Owner (2, [])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 16)),
    (.declare 1 17),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst])) 19)),
    (.declare 2 20),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 21)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 22))]

def code_22 : List Node := [
    (.declare 3 23),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))) (.store (.Owner (3, [])) 24)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (3, [.Snd, .Fst, .Fst])) 25)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (3, [.Snd, .Fst, .Snd])) 26)),
    (.eval (.call 0 [(.lend (.Owner (3, [])))]) (.ignore 27)),
    (.perform (.inspect (.copyInt (.Owner (1, [.Fst])))) 28),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((11, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((21, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((30, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((31, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.int ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0),
  (table_3_0),
  (table_4_0)]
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
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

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
end Core0.OgCopyParts

namespace Core0.OgCopyPartsBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 3 (0, []) []) 5),
    (.declare 2 6),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 7)),
    (.perform (.lastMut 3) 8),
    (.openRegion .block 9),
    (.openRegion .block 10),
    (.eval (.call 2 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.int (1)))]) (.store (.Owner (0, [.Fst])) 11)),
    (.fallTo 12),
    (.fallTo 13),
    (.perform (.watchMut 3 (0, []) []) 14),
    (.perform (.lastMut 3) 15),
    (.perform (.inspect (.copyInt (.Owner (2, [.Fst])))) 16),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.unit false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.int true)), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.int true)), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((6, [(.record (.int true) (.int true)), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_1_0 : List Row8 := [
    (((17, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((18, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.unit ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgCopyPartsBad

namespace Core0.OgCopySelf
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (0, [])) 4)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 5),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.record (.int false) (.int false))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6)]
  (code_0)
  [none, none, none, none, none, none, none]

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
end Core0.OgCopySelf
