import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgPrintHoldBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 0 8),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 9)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 10),
    (.borrow .Shared (.Owner (0, [])) 11),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.endChild 13),
    (.fallTo 14),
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
    (((6, [(.int false)]), []), (([], []), [])),
    (((7, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((15, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((16, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((17, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((18, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgPrintHoldBad

namespace Core0.OgQuestion
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (0)))]) (.test 4 8)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 5 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [.Snd, .Fst])) 7)),
    (.fallTo 12),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 6 []) (.store (.Owner (1, [.Snd, .Snd])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 14),
    (.declare 4 15),
    (.declare 9 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (9, [])) 17)),
    (.eval (.call 7 [(.lend (.Owner (9, [])))]) (.test 18 23)),
    (.openRegion .block 19),
    (.declare 2 20),
    (.eval (.atom (.copyInt (.Owner (9, [.Snd, .Fst])))) (.store (.Owner (2, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.fallTo 30),
    (.openRegion .block 24),
    (.declare 3 25),
    (.eval (.atom (.move (9, [.Snd, .Snd]))) (.store (.Owner (3, [])) 26)),
    (.declare 10 27),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (10, [])) 28)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (10, [.Snd, .Snd])) 29)),
    (.eval (.atom (.move (10, []))) .give),
    (.declare 5 31),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 32)),
    (.declare 8 33),
    (.declare 11 34),
    (.eval (.atom (.move (5, []))) (.store (.Owner (11, [])) 35)),
    (.eval (.call 7 [(.lend (.Owner (11, [])))]) (.test 36 41)),
    (.openRegion .block 37),
    (.declare 6 38),
    (.eval (.atom (.copyInt (.Owner (11, [.Snd, .Fst])))) (.store (.Owner (6, [])) 39)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (8, [])) 40)),
    (.fallTo 48),
    (.openRegion .block 42),
    (.declare 7 43),
    (.eval (.atom (.move (11, [.Snd, .Snd]))) (.store (.Owner (7, [])) 44))]

def code_44 : List Node := [
    (.declare 12 45),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (12, [])) 46)),
    (.eval (.atom (.move (7, []))) (.store (.Owner (12, [.Snd, .Snd])) 47)),
    (.eval (.atom (.move (12, []))) .give),
    (.declare 13 49),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (13, [])) 50)),
    (.eval (.call 8 [(.lend (.Owner (4, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (13, [.Snd, .Fst])) 51)),
    (.eval (.atom (.move (13, []))) .give),
    (.openRegion .block 53),
    (.declare 2 54),
    (.eval (.call 1 [(.takeExpr (.call 6 [])), (.takeExpr (.call 6 []))]) (.store (.Owner (2, [])) 55)),
    (.eval (.call 7 [(.lend (.Owner (2, [])))]) (.test 56 61)),
    (.openRegion .block 57),
    (.declare 0 58),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 59)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 60),
    (.fallTo 66),
    (.openRegion .block 62),
    (.declare 1 63),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 64)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 65),
    (.fallTo 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((10, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((14, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((24, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((25, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((26, [(.int true), (.int true), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.int true), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((27, [(.int true), (.int true), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((30, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((28, [(.int true), (.int true), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((29, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((34, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((35, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((41, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((42, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((43, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((45, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((52, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((53, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((54, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((55, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((56, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((61, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((57, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((62, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((58, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((63, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((59, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((64, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((60, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((65, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((66, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((66, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((67, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((68, [(.int true), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((69, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((70, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((71, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((72, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
  (table_2_0 ++ table_2_8),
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
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 5 = true := by rfl
theorem frame_1_30 : segment (rows evidence 1) (check g own ph evidence 1) 30 5 = true := by rfl
theorem frame_1_35 : segment (rows evidence 1) (check g own ph evidence 1) 35 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (
    OgRows.advance frame_1_30 (
    OgRows.advance frame_1_35 (by rfl))))))))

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
end Core0.OgQuestion

namespace Core0.OgQuestionBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (1)) (.int (0)))))) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 5 (0, []) []) 5),
    (.declare 4 6),
    (.declare 5 7),
    (.eval (.atom (.move (0, []))) (.store (.Owner (5, [])) 8)),
    (.eval (.call 2 [(.lend (.Owner (5, [])))]) (.test 9 14)),
    (.openRegion .block 10),
    (.declare 2 11),
    (.eval (.atom (.copyInt (.Owner (5, [.Snd, .Fst])))) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [])) 13)),
    (.fallTo 21),
    (.openRegion .block 15),
    (.declare 3 16),
    (.eval (.atom (.move (5, [.Snd, .Snd]))) (.store (.Owner (3, [])) 17)),
    (.declare 6 18),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (6, [])) 19)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (6, [.Snd, .Snd])) 20)),
    (.eval (.atom (.move (6, []))) .give),
    (.perform (.lastMut 5) 22)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.openRegion .block 24),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (2)) (.int (0)))))) (.store (.Owner (0, [])) 25)),
    (.fallTo 26),
    (.fallTo 27),
    (.perform (.watchMut 5 (0, []) []) 28),
    (.perform (.lastMut 5) 29),
    (.declare 7 30),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (7, [])) 31)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (7, [.Snd, .Fst])) 32)),
    (.eval (.atom (.move (7, []))) .give),
    (.openRegion .block 34),
    (.declare 2 35),
    (.eval (.call 0 []) (.store (.Owner (2, [])) 36)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.test 37 42)),
    (.openRegion .block 38),
    (.declare 0 39),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 40)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 41),
    (.fallTo 47),
    (.openRegion .block 43),
    (.declare 1 44)]

def code_44 : List Node := [
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 45)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 46),
    (.fallTo 47),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.int false))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])])),
    (((6, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])])),
    (((7, [(.record (.int true) (.record (.int true) (.int true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [(.mk 5 (0, []) [])]))]

def table_1_0 : List Row8 := [
    (((33, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((34, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((42, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((38, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((43, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((39, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((44, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((45, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((41, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((46, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((47, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((47, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((48, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.record (.int ()) (.record (.int ()) (.int ()))), (.unit ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgQuestionBad

namespace Core0.OgQuestionTwiceBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (0)))]) (.test 4 8)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 5 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [.Snd, .Fst])) 7)),
    (.fallTo 12),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 6 []) (.store (.Owner (1, [.Snd, .Snd])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 14),
    (.declare 4 15),
    (.declare 12 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (12, [])) 17)),
    (.eval (.call 7 [(.lend (.Owner (12, [])))]) (.test 18 23)),
    (.openRegion .block 19),
    (.declare 2 20),
    (.eval (.atom (.copyInt (.Owner (12, [.Snd, .Fst])))) (.store (.Owner (2, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.fallTo 30),
    (.openRegion .block 24),
    (.declare 3 25),
    (.eval (.atom (.move (12, [.Snd, .Snd]))) (.store (.Owner (3, [])) 26)),
    (.declare 13 27),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (13, [])) 28)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (13, [.Snd, .Snd])) 29)),
    (.eval (.atom (.move (13, []))) .give),
    (.declare 5 31),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 32)),
    (.declare 8 33),
    (.declare 14 34),
    (.eval (.atom (.move (5, []))) (.store (.Owner (14, [])) 35)),
    (.eval (.call 7 [(.lend (.Owner (14, [])))]) (.test 36 41)),
    (.openRegion .block 37),
    (.declare 6 38),
    (.eval (.atom (.copyInt (.Owner (14, [.Snd, .Fst])))) (.store (.Owner (6, [])) 39)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (8, [])) 40)),
    (.fallTo 48),
    (.openRegion .block 42),
    (.declare 7 43),
    (.eval (.atom (.move (14, [.Snd, .Snd]))) (.store (.Owner (7, [])) 44))]

def code_44 : List Node := [
    (.declare 15 45),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (15, [])) 46)),
    (.eval (.atom (.move (7, []))) (.store (.Owner (15, [.Snd, .Snd])) 47)),
    (.eval (.atom (.move (15, []))) .give),
    (.declare 11 49),
    (.declare 16 50),
    (.eval (.atom (.move (5, []))) (.store (.Owner (16, [])) 51)),
    (.eval (.call 7 [(.lend (.Owner (16, [])))]) (.test 52 57)),
    (.openRegion .block 53),
    (.declare 9 54),
    (.eval (.atom (.copyInt (.Owner (16, [.Snd, .Fst])))) (.store (.Owner (9, [])) 55)),
    (.eval (.atom (.copyInt (.Owner (9, [])))) (.store (.Owner (11, [])) 56)),
    (.fallTo 64),
    (.openRegion .block 58),
    (.declare 10 59),
    (.eval (.atom (.move (16, [.Snd, .Snd]))) (.store (.Owner (10, [])) 60)),
    (.declare 17 61),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (17, [])) 62)),
    (.eval (.atom (.move (10, []))) (.store (.Owner (17, [.Snd, .Snd])) 63)),
    (.eval (.atom (.move (17, []))) .give),
    (.declare 18 65),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (18, [])) 66))]

def code_66 : List Node := [
    (.declare 19 67),
    (.eval (.call 8 [(.lend (.Owner (4, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (19, [])) 68)),
    (.eval (.call 8 [(.lend (.Owner (19, []))), (.lend (.Owner (11, [])))]) (.store (.Owner (18, [.Snd, .Fst])) 69)),
    (.eval (.atom (.move (18, []))) .give),
    (.openRegion .block 71),
    (.declare 2 72),
    (.eval (.call 1 [(.takeExpr (.call 6 [])), (.takeExpr (.call 6 []))]) (.store (.Owner (2, [])) 73)),
    (.eval (.call 7 [(.lend (.Owner (2, [])))]) (.test 74 79)),
    (.openRegion .block 75),
    (.declare 0 76),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 77)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 78),
    (.fallTo 84),
    (.openRegion .block 80),
    (.declare 1 81),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 82)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 83),
    (.fallTo 84),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_88 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((10, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((14, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((24, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((25, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((26, [(.int true), (.int true), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.int true), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((27, [(.int true), (.int true), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((30, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((28, [(.int true), (.int true), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((29, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((34, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((35, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((41, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((42, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((43, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((45, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 15), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 15), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 15), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 16), (.retireLocal 11), (.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((70, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((71, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((72, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((73, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((74, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((79, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((75, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((80, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((76, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((81, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((77, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((82, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((78, [(.int true), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((83, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((84, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((84, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((85, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((86, [(.int true), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((87, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((88, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((89, [(.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((90, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 85), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 86), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 87), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 88), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 89), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 90)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
  (table_2_0 ++ table_2_8),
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
end Core0.OgQuestionTwiceBad

namespace Core0.OgReceiverLater
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 4)),
    (.declare 0 5),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Snd, .Fst])) 7)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd, .Snd])) 8)),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.record (.int (3)) (.int (4))))]) (.ignore 9)),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 11)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 12)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 13),
    (.eval (.call 6 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 14)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 16),
    (.declare 2 17),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) .give),
    (.openRegion .block 20),
    (.eval (.call 8 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 7 [(.lend (.Via 3 [])), (.lend (.Via 2 [.Snd]))]))]) (.store (.Via 0 [.Snd, .Snd]) 21)),
    (.eval (.call 9 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 6 [(.lend (.Via 1 []))]))]) (.ignore 22))]

def code_22 : List Node := [
    (.perform (.inspect (.copyInt (.Via 1 []))) 23),
    (.perform (.inspect (.copyInt (.Via 3 []))) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 26),
    (.declare 3 27),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (3, [])) 28)),
    (.declare 4 29),
    (.borrow .Shared (.Via 1 []) 30),
    (.borrow .Shared (.Owner (3, [])) 31),
    (.eval (.call 1 [(.lend (.Via 2 [])), (.lend (.Via 4 []))]) (.store (.Owner (4, [])) 32)),
    (.eval (.call 2 [(.lend (.Via 2 [])), (.lend (.Via 3 [])), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 33)),
    (.endChild 34),
    (.fallTo 35),
    (.endChild 36),
    (.fallTo 37),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.int true) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((15, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((30, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((31, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((33, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((34, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((35, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((36, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((37, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((38, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((39, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((40, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((41, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((42, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((43, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.int ())), (.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 4 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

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
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgReceiverLater

namespace Core0.OgReceiverLaterBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 4)),
    (.declare 0 5),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd, .Fst])) 7)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd, .Snd])) 8)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.record (.int (3)) (.int (4))))]) (.ignore 9)),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 11)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 12)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 13),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 14)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 16),
    (.declare 2 17),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) .give),
    (.openRegion .block 20),
    (.eval (.call 9 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 8 [(.lend (.Via 3 [])), (.lend (.Via 2 [.Snd]))]))]) (.store (.Via 0 [.Snd, .Snd]) 21)),
    (.eval (.call 10 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 7 [(.lend (.Via 1 []))]))]) (.ignore 22))]

def code_22 : List Node := [
    (.perform (.inspect (.copyInt (.Via 1 []))) 23),
    (.perform (.inspect (.copyInt (.Via 3 []))) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 26),
    (.eval (.call 9 [(.lend (.Via 1 [.Snd])), (.takeLiteral (.int (1)))]) (.store (.Via 1 [.Snd]) 27)),
    (.declare 2 28),
    (.eval (.call 8 [(.lend (.Via 1 [.Snd])), (.lend (.Via 0 [.Snd, .Snd]))]) (.store (.Owner (2, [])) 29)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 31),
    (.declare 3 32),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (3, [])) 33)),
    (.declare 4 34),
    (.eval (.atom (.move (3, []))) (.store (.Owner (4, [])) 35)),
    (.declare 5 36),
    (.borrow .Shared (.Via 1 []) 37),
    (.borrow .Shared (.Owner (4, [])) 38),
    (.eval (.call 3 [(.lend (.Via 2 [])), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 39)),
    (.eval (.call 2 [(.lend (.Via 2 [])), (.lend (.Via 3 [])), (.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.ignore 40)),
    (.endChild 41),
    (.fallTo 42),
    (.endChild 43),
    (.fallTo 44)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.int true) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((15, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((30, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((31, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((33, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((34, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((35, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((36, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((37, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((38, [(.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((45, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((46, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((47, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((48, [(.int false), (.int false)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((49, [(.int false), (.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((50, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.int ())), (.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ())))), (.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0 ++ table_4_8),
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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 4 (by rfl)))))
end Core0.OgReceiverLaterBad
