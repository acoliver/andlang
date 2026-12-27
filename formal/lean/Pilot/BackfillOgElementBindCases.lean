import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgElementBind
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 8)),
    (.declare 5 9),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]) (.test 12 22)),
    (.openRegion .block 13),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 14 19)),
    (.openRegion .block 15),
    (.declare 4 16),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 17)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (2, [])) 18)),
    (.fallTo 19),
    (.fallTo 20),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 21)),
    (.continueLoop)]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 25),
    (.declare 1 26),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 27)),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 29)),
    (.declare 3 30),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 31)),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 32 37)),
    (.openRegion .block 33),
    (.declare 4 34),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 35)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Snd])))]) (.store (.Owner (2, [])) 36)),
    (.fallTo 39),
    (.openRegion .block 38),
    (.fallTo 39),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 43)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (3)) (.int (1))) (.int (0))))))]) (.ignore 44))]

def code_44 : List Node := [
    (.declare 1 45),
    (.eval (.call 7 []) (.store (.Owner (1, [])) 46)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.ignore 47)),
    (.declare 5 48),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (0)) (.int (0))) (.int (0))))))) (.store (.Owner (5, [])) 49)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (5, [.Snd, .Fst, .Fst, .Fst])) 50)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (5, [.Snd, .Fst, .Fst, .Snd])) 51)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (5, [.Snd, .Fst, .Snd])) 52)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 53)),
    (.declare 2 54),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [])) 55)),
    (.declare 3 56),
    (.eval (.call 7 []) (.store (.Owner (3, [])) 57)),
    (.declare 4 58),
    (.eval (.call 0 [(.takeMove (3, []))]) (.store (.Owner (4, [])) 59)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 60),
    (.eval (.call 1 [(.takeMove (2, []))]) (.ignore 61)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((19, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((24, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((25, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((27, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((30, [(.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((31, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((32, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((37, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((38, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((34, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((39, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((35, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((36, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((40, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), []), (([], []), [])),
    (((41, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((42, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((48, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.int true)) (.int true))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.int true)) (.int true))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.int true)) (.int true))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.int true)) (.int true))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int false), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((56, [(.int false), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int false), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int false), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int false), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.int false)) (.int false))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((62, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((63, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((64, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((65, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((66, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((67, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.int true)) (.int true))))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((68, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.int ())) (.int ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.int ())) (.int ())))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16),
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
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (by rfl)))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 2 = true := by rfl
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
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgElementBind

namespace Core0.OgElementBindBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 8)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.test 9 15)),
    (.openRegion .block 10),
    (.declare 4 11),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 12)),
    (.declare 5 13),
    (.eval (.call 5 [(.lend (.Owner (4, [.Fst]))), (.takeExpr (.call 4 [(.takeExpr (.call 2 [(.lend (.Owner (2, [])))]))]))]) (.store (.Owner (5, [])) 14)),
    (.eval (.atom (.move (5, []))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 17),
    (.declare 0 18),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 19)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.int (3)) (.int (1))))))]) (.ignore 20)),
    (.eval (.call 0 [(.takeMove (0, []))]) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((16, [(.int false)]), []), (([], []), [])),
    (((17, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((25, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((26, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((27, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.int true) (.int true))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.int ()) (.int ())))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgElementBindBad

namespace Core0.OgElementBuiltin
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.takeLiteral (.record (.int (0)) (.record (.unit ()) (.int (0)))))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 8)),
    (.declare 4 9),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (4, [])) 10)),
    (.eval (.call 3 []) (.store (.Owner (4, [.Snd, .Snd])) 11)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 12)),
    (.declare 1 13),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 14)),
    (.declare 5 15),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (5, [])) 16)),
    (.eval (.call 3 []) (.store (.Owner (5, [.Snd, .Snd])) 17)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeMove (5, []))]) (.ignore 18)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 19)),
    (.declare 2 20),
    (.declare 6 21),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 23)),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.test 24 30)),
    (.openRegion .block 25),
    (.perform (.watch 4 (2, [.Snd, .Snd]) []) 26),
    (.perform (.touch 4) 27),
    (.perform (.last 4) 28),
    (.perform (.last 4) 29),
    (.fallTo 30),
    (.perform (.last 4) 31),
    (.perform (.last 4) 32),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((13, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((21, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([(4, (.loan (.loc (2, [.Snd, .Snd]))))], [(4, [])]), []))]

def table_1_24 : List Row8 := [
    (((32, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([(4, (.loan (.loc (2, [.Snd, .Snd]))))], [(4, [])]), [])),
    (((28, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((33, [(.int false), (.record (.int true) (.record (.unit true) (.int true)))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((34, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((35, [(.int false), (.record (.int true) (.record (.unit true) (.int true)))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((36, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((37, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [(.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.int ()))), (.unit ()), (.record (.int ()) (.record (.unit ()) (.int ()))), (.record (.int ()) (.record (.unit ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byMut, (.int ())), (.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (by rfl))))))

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
end Core0.OgElementBuiltin

namespace Core0.OgElementBuiltinBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (4, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.declare 5 7),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (5, [])) 8)),
    (.eval (.call 1 []) (.store (.Owner (5, [.Snd, .Snd])) 9)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 10)),
    (.declare 1 11),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 12)),
    (.perform (.watch 4 (0, []) []) 13),
    (.openRegion (.iter 13 13) 14),
    (.perform (.touch 4) 15),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 16 29)),
    (.openRegion .block 17),
    (.declare 3 18),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (0)) (.record (.unit ()) (.int (0)))))]) (.store (.Owner (3, [])) 19)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 20 23)),
    (.openRegion .block 21),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.call 5 [(.lend (.Owner (3, [])))]) (.test 24 27)),
    (.openRegion .block 25),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2)))]) (.store (.Owner (1, [])) 26)),
    (.fallTo 27),
    (.fallTo 28),
    (.continueLoop),
    (.perform (.last 4) 30),
    (.fallTo 31),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 32),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((6, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((7, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((11, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((14, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((15, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((16, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), []))]

def table_0_16 : List Row8 := [
    (((29, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((17, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((30, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((31, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((33, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((34, [(.int false), (.record (.int true) (.record (.unit true) (.int true)))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((35, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false), (.record (.int true) (.record (.unit true) (.int true)))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((37, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((38, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.unit ()), (.record (.int ()) (.record (.unit ()) (.int ()))), (.record (.int ()) (.record (.unit ()) (.int ()))), (.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgElementBuiltinBad

namespace Core0.OgElementLend
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 10)),
    (.eval (.call 6 [(.lend (.Via 1 [])), (.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.test 11 22)),
    (.openRegion .block 12),
    (.declare 4 13),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [])) 14)),
    (.eval (.call 7 [(.lend (.Via 2 [])), (.takeExpr (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]))]) (.ignore 15)),
    (.declare 5 16),
    (.borrow .Shared (.Via 0 []) 17),
    (.eval (.call 6 [(.lend (.Via 2 [])), (.takeLiteral (.int (1)))]) (.store (.Owner (5, [])) 18)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Owner (5, []))), (.lend (.Via 3 []))]) (.ignore 19)),
    (.endChild 20),
    (.fallTo 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 24),
    (.declare 4 25),
    (.eval (.call 8 [(.lend (.Via 0 []))]) (.test 26 31)),
    (.openRegion .block 27),
    (.declare 1 28),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 30)),
    (.fallTo 48),
    (.openRegion .block 32),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Fst]))]) (.test 33 35)),
    (.openRegion .block 34),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.declare 3 36),
    (.declare 7 37),
    (.declare 5 38),
    (.declare 6 39),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (6, [])) 40)),
    (.borrow .Shared (.Via 0 [.Snd, .Snd, .Fst]) 41),
    (.eval (.call 9 [(.lend (.Via 1 [.Snd, .Snd, .Fst]))]) (.store (.Owner (5, [])) 42)),
    (.eval (.call 0 [(.lend (.Owner (5, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 43)),
    (.endChild 44)]

def code_44 : List Node := [
    (.fallTo 45),
    (.eval (.atom (.move (7, []))) (.store (.Owner (3, [])) 46)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 47)),
    (.fallTo 48),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 50),
    (.declare 0 51),
    (.eval (.call 10 []) (.store (.Owner (0, [])) 52)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1)) (.int (2))))]) (.ignore 53)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (3)) (.int (4))))]) (.ignore 54)),
    (.declare 1 55),
    (.eval (.call 10 []) (.store (.Owner (1, [])) 56)),
    (.declare 4 57),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 58)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (4, []))), (.lend (.Owner (1, [])))]) (.ignore 59)),
    (.declare 2 60),
    (.declare 6 61),
    (.declare 5 62),
    (.borrow .Shared (.Owner (0, [])) 63),
    (.eval (.call 9 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 64)),
    (.eval (.call 0 [(.lend (.Owner (5, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 65)),
    (.endChild 66)]

def code_66 : List Node := [
    (.fallTo 67),
    (.eval (.atom (.move (6, []))) (.store (.Owner (2, [])) 68)),
    (.declare 3 69),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (0)) (.int (0))))))) (.store (.Owner (3, [])) 70)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (3, [.Snd, .Snd, .Fst])) 71)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [.Snd, .Snd, .Snd])) 72)),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.ignore 73)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 74),
    (.eval (.call 2 [(.lend (.Owner (3, [])))]) (.ignore 75)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((14, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((24, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((25, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((31, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((33, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((35, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((34, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((36, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((30, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((37, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((48, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((38, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((39, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((40, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((41, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lChild .Shared (.param 0 [.Snd, .Snd, .Fst]) (.mk [] (.param 0 [.Snd, .Snd, .Fst])) [(.Shared, (.param 0 [.Snd, .Snd, .Fst]))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((42, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lChild .Shared (.param 0 [.Snd, .Snd, .Fst]) (.mk [] (.param 0 [.Snd, .Snd, .Fst])) [(.Shared, (.param 0 [.Snd, .Snd, .Fst]))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((43, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lChild .Shared (.param 0 [.Snd, .Snd, .Fst]) (.mk [] (.param 0 [.Snd, .Snd, .Fst])) [(.Shared, (.param 0 [.Snd, .Snd, .Fst]))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((44, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((45, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((46, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((47, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((49, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((50, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((51, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((57, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((65, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int true), (.int true), (.int true), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((69, [(.int true), (.int true), (.int true), (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((70, [(.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((71, [(.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((72, [(.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((73, [(.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((74, [(.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((75, [(.int false), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((76, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((77, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((78, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((79, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((80, [(.record (.int false) (.record (.int false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((81, [(.int false)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((82, []), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((83, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byMut, (.int ()))] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 77), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 78), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 79), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 80), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 81), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 82), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 83)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24),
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

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 1 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (
    OgRows.advance frame_2_25 (by rfl))))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 5 = true := by rfl
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 2 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (
    OgRows.advance frame_3_25 (by rfl))))))

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_1 :
    (((List.zip g.functions evidence).drop 1).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)

theorem function_2 :
    (((List.zip g.functions evidence).drop 2).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_2) (by rfl)) (by rfl)

theorem function_3 :
    (((List.zip g.functions evidence).drop 3).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_3) (by rfl)) (by rfl)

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

theorem function_9 :
    (((List.zip g.functions evidence).drop 9).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_10 :
    (((List.zip g.functions evidence).drop 10).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_11 :
    (((List.zip g.functions evidence).drop 11).take 1).all (OgRows.valid g ifc own ph) = true := by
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
    by rfl))))))))))))
end Core0.OgElementLend

namespace Core0.OgElementLendBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 2 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1)) (.int (2))))]) (.ignore 11)),
    (.declare 1 12),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 13)),
    (.declare 2 14),
    (.declare 5 15),
    (.declare 3 16),
    (.declare 4 17),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [])) 18)),
    (.borrow .Shared (.Owner (0, [])) 19),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 20)),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 21)),
    (.endChild 22)]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.atom (.move (5, []))) (.store (.Owner (2, [])) 24)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 25),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((15, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((27, [(.int false), (.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((29, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((30, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((31, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgElementLendBad
