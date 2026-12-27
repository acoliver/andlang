import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgNestedPat
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 5 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 6)),
    (.fallTo 32),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 8 13)),
    (.openRegion .block 9),
    (.declare 1 10),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst, .Snd, .Fst]))) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (5, [])) 12)),
    (.fallTo 32),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 14 17)),
    (.openRegion .block 15),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Fst, .Snd, .Snd, .Fst]))]))]) (.store (.Owner (5, [])) 16)),
    (.fallTo 32),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 18 23)),
    (.openRegion .block 19),
    (.declare 3 20),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (3, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (5, [])) 22))]

def code_22 : List Node := [
    (.fallTo 32),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 24 29)),
    (.openRegion .block 25),
    (.declare 4 26),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (4, [])) 27)),
    (.eval (.call 7 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (5, [])) 28)),
    (.fallTo 32),
    (.openRegion .block 30),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (5, [])) 31)),
    (.fallTo 32),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 34),
    (.declare 2 35),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 36 42)),
    (.openRegion .block 37),
    (.declare 1 38),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst, .Snd, .Fst]))) (.store (.Owner (1, [])) 39)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 40)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 41)),
    (.fallTo 45),
    (.openRegion .block 43),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 44))]

def code_44 : List Node := [
    (.fallTo 45),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 47),
    (.eval (.call 8 [(.lend (.Via 0 []))]) (.test 48 52)),
    (.openRegion .block 49),
    (.declare 1 50),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Snd, .Fst]))) (.store (.Owner (1, [])) 51)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (4)) (.record (.int (0)) (.int (0))))) (.record (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.unit ())))))) (.store (.Owner (0, [])) 56)),
    (.declare 1 57),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.int (0))))) (.record (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.unit ())))))) (.store (.Owner (1, [])) 58)),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (0)) (.int (0))))))) (.store (.Owner (1, [.Snd, .Fst])) 59)),
    (.eval (.call 9 []) (.store (.Owner (1, [.Snd, .Fst, .Snd, .Snd, .Fst])) 60)),
    (.declare 2 61),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.int (0))))) (.record (.record (.int (5)) (.record (.int (0)) (.record (.int (2)) (.record (.int (0)) (.int (0)))))) (.unit ())))))) (.store (.Owner (2, [])) 62)),
    (.declare 3 63),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (9)) (.record (.int (0)) (.int (0))))) (.record (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.unit ())))))))) (.store (.Owner (3, [])) 64)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 65)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 66))]

def code_66 : List Node := [
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.ignore 67)),
    (.eval (.call 2 [(.lend (.Owner (3, [])))]) (.ignore 68)),
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.ignore 69)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((23, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int true), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((24, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int true), (.unit false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((25, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((30, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((26, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((31, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.unit false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((33, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), []), (([], []), [])),
    (((34, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((35, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((36, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((42, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((37, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((43, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((38, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((44, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((39, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((45, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((40, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((41, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((46, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))))), (.int false)]), []), (([], []), [])),
    (((47, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((48, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((52, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((49, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((50, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((51, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((53, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), []), (([], []), [])),
    (((54, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((55, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((57, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((61, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true))))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true))))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true))))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true))))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true))))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((69, [(.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.int true)))) (.record (.record (.int true) (.record (.int true) (.record (.int true) (.record (.int true) (.int true))))) (.unit true))))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((70, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((71, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((72, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((73, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((74, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.int false)))) (.record (.record (.int false) (.record (.int false) (.record (.int false) (.record (.int false) (.int false))))) (.unit false))))))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((75, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))))))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))), (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))), (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ()))))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ())))) (.record (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.int ()) (.int ()))))) (.unit ())))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
  (table_1_0 ++ table_1_8),
  (table_2_0),
  (table_3_0 ++ table_3_8 ++ table_3_16),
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
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 5 = true := by rfl
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 5 = true := by rfl
theorem frame_0_30 : segment (rows evidence 0) (check g own ph evidence 0) 30 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (
    OgRows.advance frame_0_25 (
    OgRows.advance frame_0_30 (by rfl)))))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 2 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 2 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (by rfl))))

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
    by rfl))))))))))
end Core0.OgNestedPat

namespace Core0.OgNestedPatBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.unit ()))))) (.store (.Owner (1, [])) 4)),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 5 15)),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 3 []) (.store (.Owner (2, [])) 8)),
    (.eval (.call 4 [(.lend (.Owner (2, [])))]) (.ignore 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.unit ()))))) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (4, [.Snd, .Fst])) 12)),
    (.eval (.atom (.move (2, []))) (.store (.Owner (4, [.Snd, .Fst, .Snd, .Snd])) 13)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 14)),
    (.fallTo 15),
    (.declare 5 16),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.test 17 24)),
    (.openRegion .block 18),
    (.perform (.watch 4 (1, [.Snd, .Fst, .Snd, .Snd]) []) 19),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.unit ()))))) (.store (.Owner (1, [])) 20)),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (1, [.Snd, .Fst, .Snd, .Snd])))]))]) (.store (.Owner (5, [])) 21)),
    (.perform (.last 4) 22)]

def code_22 : List Node := [
    (.perform (.last 4) 23),
    (.fallTo 27),
    (.openRegion .block 25),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 26)),
    (.fallTo 27),
    (.perform (.last 4) 28),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [])) 32)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 33)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((7, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((25, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst, .Snd, .Snd]))))], [(4, [])]), []))]

def table_0_16 : List Row8 := [
    (((26, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((27, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), [])),
    (((30, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((34, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((35, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((37, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((38, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((39, [(.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ()))), (.int ()), (.unit ()), (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgNestedPatBad

namespace Core0.OgNever
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.perform (.inspect (.copyInt (.Via 0 []))) 4),
    (.perform (.raise) 5),
    (.openRegion .block 6),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 7 12)),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 11)),
    (.perform (.raise) 12),
    (.declare 2 13),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 1 17),
    (.perform (.inspect (.copyInt (.Via 0 []))) 18),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 19 22)),
    (.openRegion .block 20),
    (.eval (.atom (.lit (.int (10)))) (.store (.Owner (1, [])) 21)),
    (.fallTo 31)]

def code_22 : List Node := [
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.test 23 26)),
    (.openRegion .block 24),
    (.eval (.atom (.lit (.int (11)))) (.store (.Owner (1, [])) 25)),
    (.fallTo 31),
    (.openRegion .block 27),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [])) 29)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.ignore 30)),
    (.perform (.raise) 31),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 33),
    (.declare 0 34),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (0, [])) 35)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 36)),
    (.declare 1 37),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 38)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.ignore 39)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((10, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((15, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((26, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((31, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((30, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((32, [(.int false), (.int false)]), []), (([], []), [])),
    (((33, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((34, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((40, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0),
  (table_4_0)]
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
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 2 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 3 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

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
  · exact both (both (frame (by rfl) frame_3) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgNever

namespace Core0.OgNeverBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.perform (.raise) 4),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 7)),
    (.declare 0 8),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 9)),
    (.perform (.watch 1 (0, []) []) 10),
    (.perform (.touch 1) 11),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 3 14),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 15)),
    (.eval (.call 0 [(.lend (.Owner (3, [])))]) (.ignore 16)),
    (.perform (.raise) 17),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 18)),
    (.perform (.touch 1) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((14, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((16, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_0 : List Row8 := [
    (((22, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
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
end Core0.OgNeverBad
