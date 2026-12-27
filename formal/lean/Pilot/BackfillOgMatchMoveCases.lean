import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgMatchMove
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 4 9)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.unit ())))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Fst, .Fst])) 7)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Snd, .Fst, .Snd])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.unit ())))))) (.store (.Owner (1, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 14),
    (.declare 4 15),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.test 16 26)),
    (.openRegion .block 17),
    (.perform (.watch 4 (0, [.Snd, .Fst, .Fst]) []) 18),
    (.declare 2 19),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Fst, .Snd])))) (.store (.Owner (2, [])) 20)),
    (.declare 5 21),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (0, [.Snd, .Fst, .Fst])))]))]) (.store (.Owner (5, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 7 [(.lend (.Owner (5, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 23)),
    (.perform (.last 4) 24),
    (.perform (.last 4) 25),
    (.fallTo 35),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.test 27 32)),
    (.openRegion .block 28),
    (.declare 3 29),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (3, [])) 30)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 34)),
    (.fallTo 35),
    (.perform (.last 4) 36),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 38),
    (.declare 1 39),
    (.declare 6 40),
    (.declare 7 41),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (7, [])) 42)),
    (.eval (.call 0 [(.lend (.Owner (7, [])))]) (.store (.Owner (6, [])) 43)),
    (.eval (.call 8 [(.lend (.Owner (6, [])))]) (.test 44 49))]

def code_44 : List Node := [
    (.openRegion .block 45),
    (.declare 0 46),
    (.eval (.atom (.move (6, [.Snd, .Fst, .Fst]))) (.store (.Owner (0, [])) 47)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 48)),
    (.fallTo 52),
    (.openRegion .block 50),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 51)),
    (.fallTo 52),
    (.declare 2 53),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.int (0))) (.record (.int (4)) (.unit ())))))) (.store (.Owner (2, [])) 54)),
    (.declare 4 55),
    (.declare 8 56),
    (.eval (.atom (.move (2, []))) (.store (.Owner (8, [])) 57)),
    (.eval (.call 8 [(.lend (.Owner (8, [])))]) (.test 58 63)),
    (.openRegion .block 59),
    (.declare 3 60),
    (.eval (.atom (.copyInt (.Owner (8, [.Snd, .Snd, .Fst])))) (.store (.Owner (3, [])) 61)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 62)),
    (.fallTo 66),
    (.openRegion .block 64),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 65)),
    (.fallTo 66)]

def code_66 : List Node := [
    (.declare 5 67),
    (.declare 9 68),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (9, [])) 69)),
    (.eval (.call 1 [(.takeExpr (.call 0 [(.lend (.Owner (9, [])))]))]) (.store (.Owner (5, [])) 70)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 71),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 72),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 73),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((11, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((14, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((26, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((27, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((32, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((18, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), [])),
    (((28, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((33, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), [])),
    (((29, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((34, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), [])),
    (((30, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((35, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((21, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), [])),
    (((31, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((36, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), [])),
    (((23, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int true), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), [])),
    (((24, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int true), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((25, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.unit false), (.int true), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((37, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), []), (([], []), [])),
    (((38, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((39, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((40, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((42, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((43, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((44, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((49, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((45, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((50, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((46, [(.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((51, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((47, [(.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((52, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((48, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((53, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((52, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((54, [(.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((53, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((55, [(.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((54, [(.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((56, [(.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((55, [(.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((57, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((56, [(.int false), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((58, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((63, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((57, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((59, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((64, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((58, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_2_32 : List Row8 := [
    (((63, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((60, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((65, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((59, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((64, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((61, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int true), (.int false), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((66, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((60, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_2_40 : List Row8 := [
    (((65, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((62, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int true), (.int true), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((67, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((61, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int true), (.int false), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((66, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((68, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((62, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int true), (.int true), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((67, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_2_48 : List Row8 := [
    (((69, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((68, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((70, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((69, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int false), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((71, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((70, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((72, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((71, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_2_56 : List Row8 := [
    (((73, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((72, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), [])),
    (((73, [(.int false), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false)))), (.int false), (.int true), (.int true), (.record (.int true) (.record (.record (.int false) (.int true)) (.record (.int true) (.unit true)))), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((74, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((75, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((76, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((77, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((78, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((79, [(.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.unit false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ()))))) [(.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [(.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 77), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 78), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 79)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32 ++ table_2_40 ++ table_2_48 ++ table_2_56),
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
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (by rfl)))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 5 = true := by rfl
theorem frame_2_40 : segment (rows evidence 2) (check g own ph evidence 2) 40 5 = true := by rfl
theorem frame_2_45 : segment (rows evidence 2) (check g own ph evidence 2) 45 5 = true := by rfl
theorem frame_2_50 : segment (rows evidence 2) (check g own ph evidence 2) 50 5 = true := by rfl
theorem frame_2_55 : segment (rows evidence 2) (check g own ph evidence 2) 55 4 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (
    OgRows.advance frame_2_25 (
    OgRows.advance frame_2_30 (
    OgRows.advance frame_2_35 (
    OgRows.advance frame_2_40 (
    OgRows.advance frame_2_45 (
    OgRows.advance frame_2_50 (
    OgRows.advance frame_2_55 (by rfl))))))))))))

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
end Core0.OgMatchMove

namespace Core0.OgMatchText
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.ignore 4)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 5 8)),
    (.openRegion .block 6),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 7)),
    (.fallTo 15),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 11)),
    (.fallTo 15),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (1, [])) 14)),
    (.fallTo 15),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 17),
    (.declare 0 18),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 19)),
    (.declare 1 20),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0)))]) (.test 22 25))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 24)),
    (.fallTo 28),
    (.openRegion .block 26),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 27)),
    (.fallTo 28),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 30),
    (.declare 1 31),
    (.perform (.inspect (.copyInt (.Via 0 []))) 32),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 33 36)),
    (.openRegion .block 34),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 35)),
    (.fallTo 39),
    (.openRegion .block 37),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 38)),
    (.fallTo 39),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 41),
    (.declare 3 42),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 43)),
    (.declare 0 44)]

def code_44 : List Node := [
    (.eval (.call 7 []) (.store (.Owner (0, [])) 45)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeExpr (.call 7 []))]) (.ignore 46)),
    (.perform (.watch 1 (0, []) []) 47),
    (.declare 2 48),
    (.perform (.touch 1) 49),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 50)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0)))]) (.test 51 54)),
    (.openRegion .block 52),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 53)),
    (.fallTo 61),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0)))]) (.test 55 58)),
    (.openRegion .block 56),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [])) 57)),
    (.fallTo 61),
    (.openRegion .block 59),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [])) 60)),
    (.fallTo 61),
    (.perform (.touch 1) 62),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (2, [])) 63)),
    (.perform (.last 1) 64),
    (.perform (.last 1) 65),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give)]

def code_66 : List Node := [
    (.openRegion .block 67),
    (.declare 1 68),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 69)),
    (.declare 0 70),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 71)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 72),
    (.declare 2 73),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [])) 74)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.ignore 75)),
    (.eval (.call 3 []) (.ignore 76)),
    (.eval (.call 1 []) (.ignore 77)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((12, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((16, [(.int false), (.int false)]), []), (([], []), [])),
    (((17, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((23, [(.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, [(.int false), (.int false)]), []), (([], []), [])),
    (((30, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((32, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((36, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((34, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((37, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((35, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((38, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((39, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((40, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((41, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((42, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((43, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((44, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((45, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((46, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((47, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_8 : List Row8 := [
    (((48, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((49, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((50, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((51, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((54, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((52, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((55, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((58, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_16 : List Row8 := [
    (((53, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((56, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((59, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((61, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((57, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((60, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((62, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((63, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_24 : List Row8 := [
    (((64, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((65, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((66, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((67, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((68, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((69, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((70, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((71, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((72, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((73, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((74, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((75, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((76, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), [])),
    (((77, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((78, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((79, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((80, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((81, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 78), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 79), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 80), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 81)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24),
  (table_4_0 ++ table_4_8),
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
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 1 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (by rfl)))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 5 = true := by rfl
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 1 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (
    OgRows.advance frame_3_25 (by rfl))))))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 2 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (by rfl)))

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
  exact both (both (frame (by rfl) frame_4) (by rfl)) (by rfl)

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
end Core0.OgMatchText

namespace Core0.OgMatchTextBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.ignore 7)),
    (.perform (.watch 1 (0, []) []) 8),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 9)),
    (.declare 3 10),
    (.perform (.touch 1) 11),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0)))]) (.test 13 16)),
    (.openRegion .block 14),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 15)),
    (.fallTo 19),
    (.openRegion .block 17),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 18)),
    (.fallTo 19),
    (.perform (.last 1) 20),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.eval (.call 0 []) (.ignore 23)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((21, []), []), (([], []), [])),
    (((22, []), [((.lOpen .block), [])]), (([], []), [])),
    (((23, []), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((27, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((28, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgMatchTextBad

namespace Core0.OgMatchViewBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd])) 7)),
    (.declare 4 8),
    (.eval (.atom (.move (0, []))) (.store (.Owner (4, [])) 9)),
    (.eval (.call 2 [(.lend (.Owner (4, [])))]) (.test 10 15)),
    (.openRegion .block 11),
    (.declare 1 12),
    (.eval (.atom (.move (4, [.Snd, .Snd]))) (.store (.Owner (1, [])) 13)),
    (.perform (.watch 2 (1, []) []) 14),
    (.fallTo 18),
    (.openRegion .block 16),
    (.perform (.watch 2 (3, []) []) 17),
    (.fallTo 18),
    (.perform (.touch 2) 19),
    (.perform (.last 2) 20),
    (.perform (.last 2) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.int true))), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.int true))), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.int true))), (.int false), (.unit false), (.int true), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((13, [(.record (.int false) (.record (.unit false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((18, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((14, [(.record (.int false) (.record (.unit false) (.int false))), (.int true), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((19, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((20, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.unit false) (.int false))), (.int false), (.unit false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((22, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.int ()), (.unit ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23)]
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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgMatchViewBad

namespace Core0.OgMethodView
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (3)) (.int (4))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.bindView 7)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 8),
    (.endChild 9),
    (.fallTo 10),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 12),
    (.returnView 1 [.Snd])]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((8, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((11, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.record (.int ()) (.int ())))] (.view .Shared (.int ()) (.default true)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgMethodView
