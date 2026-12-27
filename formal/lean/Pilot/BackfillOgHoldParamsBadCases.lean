import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgHoldParamsBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.store (.Via 0 []) 3)),
    (.eval (.atom (.copyInt (.Via 0 []))) .give),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 9),
    (.declare 1 10),
    (.declare 3 11),
    (.declare 2 12),
    (.borrow .Shared (.Via 0 []) 13),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (2, [])) 14)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 15)),
    (.endChild 16),
    (.fallTo 17),
    (.eval (.atom (.move (3, []))) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (0, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 23)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((8, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((19, [(.int false)]), []), (([], []), [])),
    (((20, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((25, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgHoldParamsBad

namespace Core0.OgIfBranch
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Snd])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (2)))]) (.store (.Owner (2, [.Snd, .Fst])) 11)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 6 14),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 15)),
    (.declare 1 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 17)),
    (.openRegion (.iter 17 17) 18),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.test 19 42)),
    (.openRegion .block 20),
    (.declare 7 21),
    (.declare 8 22)]

def code_22 : List Node := [
    (.eval (.call 0 [(.lend (.Owner (6, [])))]) (.store (.Owner (8, [])) 23)),
    (.eval (.call 6 [(.lend (.Owner (8, [])))]) (.test 24 29)),
    (.openRegion .block 25),
    (.declare 3 26),
    (.eval (.atom (.copyInt (.Owner (8, [.Snd, .Fst])))) (.store (.Owner (3, [])) 27)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (7, [])) 28)),
    (.fallTo 36),
    (.openRegion .block 30),
    (.declare 4 31),
    (.eval (.atom (.move (8, [.Snd, .Snd]))) (.store (.Owner (4, [])) 32)),
    (.declare 9 33),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (9, [])) 34)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (9, [.Snd, .Snd])) 35)),
    (.eval (.atom (.move (9, []))) .give),
    (.eval (.atom (.copyInt (.Owner (7, [])))) (.test 37 40)),
    (.openRegion .block 38),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 39)),
    (.fallTo 40),
    (.fallTo 41),
    (.continueLoop),
    (.fallTo 43),
    (.declare 5 44)]

def code_44 : List Node := [
    (.eval (.call 7 [(.takeExpr (.call 5 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1)))]) (.test 45 48)),
    (.openRegion .block 46),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (5, [])) 47)),
    (.fallTo 51),
    (.openRegion .block 49),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 50)),
    (.fallTo 51),
    (.declare 10 52),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 53),
    (.eval (.call 3 [(.lend (.Owner (5, []))), (.takeLiteral (.int (1)))]) (.test 54 57)),
    (.openRegion .block 55),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0)))]) (.store (.Owner (10, [])) 56)),
    (.fallTo 60),
    (.openRegion .block 58),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (10, [])) 59)),
    (.fallTo 60),
    (.eval (.atom (.copyInt (.Owner (10, [])))) (.test 61 64)),
    (.openRegion .block 62),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (10)))]) (.store (.Owner (1, [])) 63)),
    (.fallTo 64),
    (.declare 11 65),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (11, [])) 66))]

def code_66 : List Node := [
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (11, [.Snd, .Fst])) 67)),
    (.eval (.atom (.move (11, []))) .give),
    (.openRegion .block 69),
    (.declare 0 70),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 71)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 72)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5)))]) (.ignore 73)),
    (.declare 3 74),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 75)),
    (.eval (.call 6 [(.lend (.Owner (3, [])))]) (.test 76 81)),
    (.openRegion .block 77),
    (.declare 1 78),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd, .Fst])))) (.store (.Owner (1, [])) 79)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 80),
    (.fallTo 86),
    (.openRegion .block 82),
    (.declare 2 83),
    (.eval (.atom (.move (3, [.Snd, .Snd]))) (.store (.Owner (2, [])) 84)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 85),
    (.fallTo 86),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_88 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((12, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((13, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((42, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((43, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((44, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((45, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((48, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((23, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((46, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((49, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((24, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((47, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((50, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((30, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((51, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((26, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((31, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((52, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((27, [(.int false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((32, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((53, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((28, [(.int false), (.int true), (.unit false), (.int true), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((33, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((54, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((57, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((36, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((34, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((55, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((58, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), []))]

def table_1_40 : List Row8 := [
    (((37, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((40, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((35, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((56, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((59, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((38, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((41, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((60, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), []))]

def table_1_48 : List Row8 := [
    (((39, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((61, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((64, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((62, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((65, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((63, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((66, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), [])),
    (((67, [(.int false), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((68, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((69, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((70, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((71, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((72, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((73, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((74, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((75, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((76, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((81, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((77, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((82, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((78, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((83, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((79, [(.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((84, [(.int true), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((80, [(.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((85, [(.int true), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((86, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((86, [(.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((87, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((88, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((89, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((90, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((91, [(.int true), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((92, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 87), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 88), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 89), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 90), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 91), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 92)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32 ++ table_1_40 ++ table_1_48),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 1 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 5 = true := by rfl
theorem frame_1_30 : segment (rows evidence 1) (check g own ph evidence 1) 30 5 = true := by rfl
theorem frame_1_35 : segment (rows evidence 1) (check g own ph evidence 1) 35 5 = true := by rfl
theorem frame_1_40 : segment (rows evidence 1) (check g own ph evidence 1) 40 5 = true := by rfl
theorem frame_1_45 : segment (rows evidence 1) (check g own ph evidence 1) 45 5 = true := by rfl
theorem frame_1_50 : segment (rows evidence 1) (check g own ph evidence 1) 50 5 = true := by rfl
theorem frame_1_55 : segment (rows evidence 1) (check g own ph evidence 1) 55 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (
    OgRows.advance frame_1_30 (
    OgRows.advance frame_1_35 (
    OgRows.advance frame_1_40 (
    OgRows.advance frame_1_45 (
    OgRows.advance frame_1_50 (
    OgRows.advance frame_1_55 (by rfl))))))))))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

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
end Core0.OgIfBranch

namespace Core0.OgIfBranchBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 1 [])), (.takeLiteral (.int (0)))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (2, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (2, [.Snd, .Snd])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 9),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (3, [])) 10)),
    (.declare 4 11),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (4, [])) 12)),
    (.eval (.call 7 [(.lend (.Owner (4, []))), (.lend (.Via 1 []))]) (.store (.Owner (3, [.Snd, .Fst])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17)),
    (.perform (.watchMut 5 (0, []) []) 18),
    (.perform (.lastMut 5) 19),
    (.openRegion .block 20),
    (.declare 1 21),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.declare 5 24),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 25)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (5, [])) 26)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 27)),
    (.fallTo 28),
    (.fallTo 29),
    (.perform (.watchMut 5 (0, []) []) 30),
    (.declare 6 31),
    (.declare 7 32),
    (.declare 8 33),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (8, [])) 34)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (7, [])) 35)),
    (.eval (.call 9 [(.lend (.Owner (7, [])))]) (.test 36 41)),
    (.openRegion .block 37),
    (.declare 3 38),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd, .Fst])))) (.store (.Owner (3, [])) 39)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (6, [])) 40)),
    (.fallTo 48),
    (.openRegion .block 42),
    (.declare 4 43),
    (.eval (.atom (.move (7, [.Snd, .Snd]))) (.store (.Owner (4, [])) 44))]

def code_44 : List Node := [
    (.declare 9 45),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (9, [])) 46)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (9, [.Snd, .Snd])) 47)),
    (.eval (.atom (.move (9, []))) .give),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.test 49 64)),
    (.openRegion .block 50),
    (.perform (.lastMut 5) 51),
    (.openRegion .block 52),
    (.declare 1 53),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [])) 54)),
    (.openRegion .block 55),
    (.declare 10 56),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (10, [])) 57)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (10, [])) 58)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (10, []))]) (.ignore 59)),
    (.fallTo 60),
    (.fallTo 61),
    (.perform (.watchMut 5 (0, []) []) 62),
    (.perform (.lastMut 5) 63),
    (.fallTo 64),
    (.perform (.lastMut 5) 65),
    (.declare 11 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (11, [])) 67)),
    (.eval (.atom (.move (11, []))) .give),
    (.openRegion .block 69),
    (.declare 2 70),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 71)),
    (.eval (.call 9 [(.lend (.Owner (2, [])))]) (.test 72 77)),
    (.openRegion .block 73),
    (.declare 0 74),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 75)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 76),
    (.fallTo 82),
    (.openRegion .block 78),
    (.declare 1 79),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 80)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 81),
    (.fallTo 82),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_88 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((14, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((15, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])])),
    (((19, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((22, [(.int true), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int true), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((30, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])])),
    (((31, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])])),
    (((32, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])])),
    (((33, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])])),
    (((34, [(.int true), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])]))]

def table_2_0 : List Row8 := [
    (((68, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((69, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((70, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((71, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((72, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((77, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((73, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((78, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((74, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((79, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((75, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((80, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((76, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((81, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((82, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((82, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((83, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((84, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((85, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((86, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((87, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((88, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((89, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.int ()), (.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 83), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 84), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 85), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 86), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 87), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 88), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 89)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16),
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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgIfBranchBad

namespace Core0.OgIfKeepBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Snd])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 5 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [.Snd, .Fst])) 11)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 4 14),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 15)),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17)),
    (.perform (.watch 1 (0, []) []) 18),
    (.declare 5 19),
    (.declare 6 20),
    (.perform (.touch 1) 21),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (6, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 6 [(.lend (.Owner (6, [])))]) (.test 23 28)),
    (.openRegion .block 24),
    (.declare 2 25),
    (.eval (.atom (.copyInt (.Owner (6, [.Snd, .Fst])))) (.store (.Owner (2, [])) 26)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (5, [])) 27)),
    (.fallTo 36),
    (.openRegion .block 29),
    (.declare 3 30),
    (.eval (.atom (.move (6, [.Snd, .Snd]))) (.store (.Owner (3, [])) 31)),
    (.declare 7 32),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (7, [])) 33)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (7, [.Snd, .Snd])) 34)),
    (.perform (.last 1) 35),
    (.eval (.atom (.move (7, []))) .give),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 37 42)),
    (.openRegion .block 38),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.ignore 39)),
    (.perform (.touch 1) 40),
    (.perform (.last 1) 41),
    (.fallTo 42),
    (.perform (.last 1) 43),
    (.declare 8 44)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (8, [])) 45)),
    (.perform (.last 1) 46),
    (.eval (.atom (.move (8, []))) .give),
    (.openRegion .block 48),
    (.declare 2 49),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 50)),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.test 51 56)),
    (.openRegion .block 52),
    (.declare 0 53),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 54)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 55),
    (.fallTo 61),
    (.openRegion .block 57),
    (.declare 1 58),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 59)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 60),
    (.fallTo 61),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((12, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((13, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((15, [(.int false), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((16, [(.int false), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((19, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_8 : List Row8 := [
    (((20, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((21, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((22, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((23, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((28, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((24, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((29, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((25, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_16 : List Row8 := [
    (((30, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((31, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((27, [(.int true), (.unit false), (.int true), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((32, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((36, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((33, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((37, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_24 : List Row8 := [
    (((42, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((34, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((38, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((43, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((35, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((44, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((45, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((46, [(.int true), (.unit false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((47, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((48, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((49, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((50, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((51, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((56, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((52, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((57, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((53, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((58, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((54, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((59, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((55, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((60, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((61, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((61, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((62, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((63, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((64, [(.int true), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((65, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((66, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24),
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
end Core0.OgIfKeepBad

namespace Core0.OgInstance
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 7 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (7, [])) 4)),
    (.declare 0 5),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd])) 7)),
    (.declare 1 8),
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 9)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.bindView 10)),
    (.endChild 11),
    (.fallTo 12),
    (.declare 3 13),
    (.declare 4 14),
    (.declare 5 15),
    (.declare 6 16),
    (.borrow .Shared (.Owner (1, [])) 17),
    (.openRegion .block 18),
    (.eval (.call 5 []) (.store (.Owner (3, [])) 19)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.ignore 20)),
    (.eval (.call 3 [(.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 21)),
    (.eval (.call 4 [(.takeLiteral (.record (.int (1)) (.int (2))))]) (.store (.Owner (5, [])) 22))]

def code_22 : List Node := [
    (.eval (.atom (.copyInt (.Owner (5, [.Fst])))) (.store (.Owner (6, [])) 23)),
    (.perform (.inspect (.copyInt (.Owner (7, [])))) 24),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 25),
    (.perform (.inspect (.copyInt (.Owner (6, [])))) 26),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 28),
    (.declare 1 29),
    (.eval (.atom (.move (0, [.Snd]))) (.store (.Owner (1, [.Fst])) 30)),
    (.eval (.atom (.move (0, [.Fst]))) (.store (.Owner (1, [.Snd])) 31)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 33),
    (.returnView 0 [.Fst]),
    (.openRegion .block 35),
    (.declare 3 36),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 37)),
    (.declare 1 38),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 39)),
    (.openRegion (.iter 39 39) 40),
    (.eval (.call 7 [(.lend (.Via 0 []))]) (.test 41 45)),
    (.openRegion .block 42),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 43)),
    (.fallTo 44)]

def code_44 : List Node := [
    (.continueLoop),
    (.fallTo 46),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 48),
    (.declare 1 49),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (1, [.Fst])) 50)),
    (.eval (.atom (.copyInt (.Owner (0, [.Fst])))) (.store (.Owner (1, [.Snd])) 51)),
    (.eval (.atom (.move (1, []))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lChild .Shared (.loc (1, [.Snd])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((16, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((17, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((18, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((19, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((20, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((21, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((22, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((23, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((24, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((25, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), [])),
    (((26, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((27, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((28, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((29, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((30, [(.record (.int true) (.int false)), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((31, [(.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((32, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((33, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((34, [(.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((35, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((38, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((39, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((40, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((41, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((45, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((42, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((46, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((43, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((44, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((47, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((48, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((49, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((50, [(.record (.int true) (.int true)), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((51, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((52, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((53, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((54, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((55, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8),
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
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (
    OgRows.advance frame_0_25 (by rfl))))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 3 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (by rfl)))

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
  rfl
end Core0.OgInstance

namespace Core0.OgInstanceBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst])) 4)),
    (.eval (.call 3 []) (.store (.Owner (0, [.Snd])) 5)),
    (.declare 1 6),
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 7)),
    (.perform (.inspect (.copyInt (.Owner (1, [.Fst])))) 8),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 10),
    (.declare 1 11),
    (.eval (.call 2 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.call 2 [(.takeMove (0, []))]) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 1 17),
    (.eval (.atom (.move (0, [.Snd]))) (.store (.Owner (1, [.Fst])) 18)),
    (.eval (.atom (.move (0, [.Fst]))) (.store (.Owner (1, [.Snd])) 19)),
    (.eval (.atom (.move (1, []))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((9, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((15, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.record (.int true) (.int false)), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((19, [(.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((20, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgInstanceBad
