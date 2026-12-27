import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgHeadLend
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 2 9),
    (.declare 3 10),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (3, [])) 11)),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.eval (.call 8 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (1)))]) (.ignore 15)),
    (.declare 4 16),
    (.declare 1 17),
    (.declare 2 18),
    (.declare 3 19),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 20)),
    (.borrow .Shared (.Via 0 []) 21),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 23)),
    (.eval (.call 7 [(.takeExpr (.call 1 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]))]) (.store (.Owner (4, [])) 24)),
    (.endChild 25),
    (.fallTo 26),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 27 29)),
    (.openRegion .block 28),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.declare 7 30),
    (.declare 5 31),
    (.declare 6 32),
    (.borrow .Shared (.Via 0 []) 33),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (5, [])) 34)),
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (5, [])))]) (.store (.Owner (6, [])) 35)),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.lend (.Via 1 [.Snd]))]) (.store (.Owner (7, [])) 36)),
    (.endChild 37),
    (.fallTo 38),
    (.eval (.atom (.copyInt (.Owner (7, [])))) (.test 39 41)),
    (.openRegion .block 40),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.declare 8 42),
    (.declare 10 43),
    (.declare 9 44)]

def code_44 : List Node := [
    (.borrow .Shared (.Via 0 []) 45),
    (.eval (.call 9 [(.takeExpr (.call 0 [(.lend (.Via 1 []))])), (.takeLiteral (.int (1)))]) (.store (.Owner (9, [])) 46)),
    (.eval (.call 9 [(.takeExpr (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (9, [])))])), (.takeLiteral (.int (4)))]) (.store (.Owner (10, [])) 47)),
    (.endChild 48),
    (.fallTo 49),
    (.eval (.atom (.move (10, []))) (.store (.Owner (8, [])) 50)),
    (.eval (.atom (.move (8, []))) .give),
    (.openRegion .block 52),
    (.declare 0 53),
    (.eval (.call 10 []) (.store (.Owner (0, [.Fst])) 54)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (0, [.Snd])) 55)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 56)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((13, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((21, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((24, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((25, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((26, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((27, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((29, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((28, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((30, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((31, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((33, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((34, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((35, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((36, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((37, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((38, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((39, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((41, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((40, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((42, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((43, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((44, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_32 : List Row8 := [
    (((45, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((46, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((47, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((48, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((49, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((50, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((51, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((52, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((53, [(.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((54, [(.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((55, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((57, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((58, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((59, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((60, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((61, [(.int true), (.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((62, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 51), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 59), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24 ++ table_3_32),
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

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 5 = true := by rfl
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 5 = true := by rfl
theorem frame_3_30 : segment (rows evidence 3) (check g own ph evidence 3) 30 5 = true := by rfl
theorem frame_3_35 : segment (rows evidence 3) (check g own ph evidence 3) 35 3 = true := by rfl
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
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgHeadLend

namespace Core0.OgHeadLendBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 2 9),
    (.declare 3 10),
    (.eval (.call 8 [(.takeExpr (.call 7 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (3, [])) 11)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (2)))]) (.ignore 15)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 17),
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (1)))]) (.ignore 18)),
    (.declare 4 19),
    (.declare 1 20),
    (.declare 2 21),
    (.declare 3 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 23)),
    (.borrow .Shared (.Via 0 []) 24),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.store (.Owner (1, [])) 25)),
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 26)),
    (.eval (.call 8 [(.takeExpr (.call 1 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]))]) (.store (.Owner (4, [])) 27)),
    (.endChild 28),
    (.fallTo 29),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 30 32)),
    (.openRegion .block 31),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.declare 5 33),
    (.declare 7 34),
    (.declare 6 35),
    (.borrow .Shared (.Via 0 []) 36),
    (.eval (.call 10 [(.takeExpr (.call 0 [(.lend (.Via 1 []))])), (.takeLiteral (.int (1)))]) (.store (.Owner (6, [])) 37)),
    (.eval (.call 10 [(.takeExpr (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (6, [])))])), (.takeLiteral (.int (4)))]) (.store (.Owner (7, [])) 38)),
    (.endChild 39),
    (.fallTo 40),
    (.eval (.atom (.move (7, []))) (.store (.Owner (5, [])) 41)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 43),
    (.declare 0 44)]

def code_44 : List Node := [
    (.eval (.call 11 []) (.store (.Owner (0, [.Fst])) 45)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (0, [.Snd])) 46)),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 47)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((13, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((14, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((16, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((17, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((21, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((24, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((42, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((43, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((44, [(.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((45, [(.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((46, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((47, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_6_0 : List Row8 := [
    (((48, [(.int false), (.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((49, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((50, [(.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((51, [(.int false), (.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((52, [(.int true), (.int true)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((53, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 51), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0 ++ table_4_8),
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
  exact left (left (left (right (miss 4 (by rfl)))))
end Core0.OgHeadLendBad

namespace Core0.OgHeldViaBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 6 []) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 11),
    (.declare 2 12),
    (.borrow .Shared (.Via 1 []) 13),
    (.eval (.call 1 [(.lend (.Via 2 []))]) (.store (.Owner (2, [])) 14)),
    (.eval (.call 0 [(.lend (.Via 2 [])), (.lend (.Owner (2, [])))]) (.ignore 15)),
    (.endChild 16),
    (.fallTo 17),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 19),
    (.declare 0 20),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst])) 21)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 22))]

def code_22 : List Node := [
    (.declare 1 23),
    (.eval (.call 6 []) (.store (.Owner (1, [.Fst])) 24)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [.Snd])) 25)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 26)),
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
    (((10, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((18, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((19, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((20, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.int true)), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((26, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((28, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((29, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byMut, (.record (.int ()) (.int ())))] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8),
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
end Core0.OgHeldViaBad

namespace Core0.OgHoist
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.ignore 7)),
    (.declare 1 8),
    (.eval (.call 9 []) (.store (.Owner (1, [])) 9)),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 []))]))]))]) (.ignore 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.eval (.call 8 [(.lend (.Via 1 [])), (.takeExpr (.call 10 [(.lend (.Via 0 [])), (.lend (.Via 2 []))]))]) (.ignore 13)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 15),
    (.declare 3 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 17)),
    (.eval (.call 8 [(.lend (.Via 1 [])), (.takeExpr (.call 10 [(.lend (.Via 0 [])), (.lend (.Owner (3, [])))]))]) (.ignore 18)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 20),
    (.declare 3 21),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 10 [(.lend (.Via 0 [])), (.lend (.Owner (2, [.Fst])))]) (.store (.Owner (3, [.Fst])) 23)),
    (.eval (.atom (.move (2, [.Snd]))) (.store (.Owner (3, [.Snd])) 24)),
    (.eval (.call 11 [(.lend (.Via 1 [])), (.takeMove (3, []))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 27),
    (.declare 0 28),
    (.eval (.call 9 []) (.store (.Owner (0, [])) 29)),
    (.declare 1 30),
    (.eval (.call 9 []) (.store (.Owner (1, [])) 31)),
    (.declare 2 32),
    (.eval (.call 9 []) (.store (.Owner (2, [])) 33)),
    (.declare 6 34),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 35)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (6, [.Fst])) 36)),
    (.eval (.call 9 []) (.store (.Owner (6, [.Snd])) 37)),
    (.eval (.call 11 [(.lend (.Owner (1, []))), (.takeMove (6, []))]) (.ignore 38)),
    (.declare 3 39),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 40)),
    (.declare 7 41),
    (.borrow .Shared (.Owner (3, [])) 42),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 43)),
    (.eval (.call 2 [(.lend (.Owner (3, []))), (.lend (.Owner (0, []))), (.lend (.Owner (7, [])))]) (.ignore 44))]

def code_44 : List Node := [
    (.endChild 45),
    (.fallTo 46),
    (.declare 8 47),
    (.borrow .Shared (.Owner (3, [])) 48),
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.store (.Owner (8, [])) 49)),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (0, []))), (.lend (.Owner (8, [])))]) (.ignore 50)),
    (.endChild 51),
    (.fallTo 52),
    (.declare 4 53),
    (.eval (.call 9 []) (.store (.Owner (4, [])) 54)),
    (.declare 9 55),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (9, [])) 56)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (9, [.Fst])) 57)),
    (.eval (.call 9 []) (.store (.Owner (9, [.Snd])) 58)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Owner (4, []))), (.takeMove (9, []))]) (.ignore 59)),
    (.declare 5 60),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (5, [])) 61)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 62),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 63),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 64),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((11, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((14, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((19, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((20, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.record (.int true) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.record (.int true) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((26, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_8 : List Row8 := [
    (((34, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_16 : List Row8 := [
    (((42, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_24 : List Row8 := [
    (((50, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_32 : List Row8 := [
    (((58, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_6_0 : List Row8 := [
    (((65, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((66, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((67, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((68, []), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((69, [(.int false), (.int false)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((70, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11), ((.mk [(.byBorrow, (.int ())), (.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byBorrow, (.int ())), (.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0 ++ table_5_8 ++ table_5_16 ++ table_5_24 ++ table_5_32),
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

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 2 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (by rfl))

theorem frame_5_0 : segment (rows evidence 5) (check g own ph evidence 5) 0 5 = true := by rfl
theorem frame_5_5 : segment (rows evidence 5) (check g own ph evidence 5) 5 5 = true := by rfl
theorem frame_5_10 : segment (rows evidence 5) (check g own ph evidence 5) 10 5 = true := by rfl
theorem frame_5_15 : segment (rows evidence 5) (check g own ph evidence 5) 15 5 = true := by rfl
theorem frame_5_20 : segment (rows evidence 5) (check g own ph evidence 5) 20 5 = true := by rfl
theorem frame_5_25 : segment (rows evidence 5) (check g own ph evidence 5) 25 5 = true := by rfl
theorem frame_5_30 : segment (rows evidence 5) (check g own ph evidence 5) 30 5 = true := by rfl
theorem frame_5_35 : segment (rows evidence 5) (check g own ph evidence 5) 35 4 = true := by rfl
theorem frame_5 : (rows evidence 5).all (check g own ph evidence 5) = true :=
  OgRows.advance frame_5_0 (
    OgRows.advance frame_5_5 (
    OgRows.advance frame_5_10 (
    OgRows.advance frame_5_15 (
    OgRows.advance frame_5_20 (
    OgRows.advance frame_5_25 (
    OgRows.advance frame_5_30 (
    OgRows.advance frame_5_35 (by rfl))))))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_4) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_5) (by rfl)) (by rfl)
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
end Core0.OgHoist

namespace Core0.OgHoistBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 5)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]))]) (.ignore 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 10)),
    (.declare 3 11),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 3 [(.lend (.Via 1 [])), (.takeExpr (.call 7 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]))]) (.ignore 13)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 15),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17)),
    (.declare 1 18),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 19)),
    (.declare 2 20),
    (.borrow .Shared (.Owner (1, [])) 21),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 1 [(.lend (.Owner (1, []))), (.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 23)),
    (.endChild 24),
    (.fallTo 25),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 26),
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
    (((5, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((14, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((27, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((30, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((31, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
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
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgHoistBad
