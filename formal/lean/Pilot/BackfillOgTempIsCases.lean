import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgTempIs
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 6)),
    (.declare 4 7),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 10 20)),
    (.openRegion .block 11),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 5 14),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (5, [])) 15)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (5, [.Snd, .Snd])) 16)),
    (.eval (.atom (.move (5, []))) .give),
    (.fallTo 18),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 19)),
    (.continueLoop),
    (.fallTo 21),
    (.declare 6 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (6, [])) 23)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 25),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 26 31)),
    (.openRegion .block 27),
    (.declare 1 28),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (0)) (.unit ())))))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 30)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 32),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.int (0)) (.record (.int (0)) (.unit ())))))) (.store (.Owner (2, [])) 33)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 35),
    (.declare 2 36),
    (.eval (.call 8 [(.takeExpr (.call 0 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]))]) (.store (.Owner (2, [])) 37)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 39),
    (.declare 3 40),
    (.declare 4 41),
    (.eval (.call 8 [(.takeExpr (.call 0 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]))]) (.store (.Owner (4, [])) 42)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 43 46)),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.eval (.call 9 [(.takeExpr (.call 1 [(.lend (.Via 2 []))]))]) (.store (.Owner (4, [])) 45)),
    (.fallTo 46),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (3, [])) 47)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 49),
    (.declare 0 50),
    (.eval (.call 10 []) (.store (.Owner (0, [])) 51)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3)))]) (.ignore 52)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5)))]) (.ignore 53)),
    (.declare 1 54),
    (.declare 4 55),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (4, [])) 56)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (1, [])) 57)),
    (.declare 2 58),
    (.declare 5 59),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (5, [])) 60)),
    (.declare 6 61),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (6, [])) 62)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (5, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 63)),
    (.declare 3 64),
    (.declare 7 65),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (7, [])) 66))]

def code_66 : List Node := [
    (.eval (.call 12 [(.takeExpr (.call 9 [(.takeExpr (.call 1 [(.lend (.Owner (7, [])))]))]))]) (.store (.Owner (3, [])) 67)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 68),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 69),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 70),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((13, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.int true), (.int true), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((24, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), []), (([], []), [])),
    (((25, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((32, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((28, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((33, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((29, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((30, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((34, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((35, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((38, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((39, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((40, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((42, [(.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((43, [(.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((46, [(.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((44, [(.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((47, [(.int false), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((45, [(.int false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((48, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((49, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((50, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((56, [(.int true), (.int false), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((64, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((69, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((70, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((71, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((72, [(.int false), (.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((73, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((74, [(.record (.int true) (.record (.unit true) (.int true)))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((75, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true))))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((76, []), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((77, [(.int false), (.int true)]), []), (([], []), []))]

def table_12_0 : List Row8 := [
    (((78, [(.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.int ()))), (.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ()))))) [(.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byTake, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [(.byTake, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 77), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 78)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0 ++ table_1_8),
  (table_2_0),
  (table_3_0 ++ table_3_8),
  (table_4_0 ++ table_4_8 ++ table_4_16),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0),
  (table_10_0),
  (table_11_0),
  (table_12_0)]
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
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 3 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (by rfl)))))

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)

theorem function_1 :
    (((List.zip g.functions evidence).drop 1).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)

theorem function_2 :
    (((List.zip g.functions evidence).drop 2).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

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

theorem function_9 :
    (((List.zip g.functions evidence).drop 9).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_10 :
    (((List.zip g.functions evidence).drop 10).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_11 :
    (((List.zip g.functions evidence).drop 11).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_12 :
    (((List.zip g.functions evidence).drop 12).take 1).all (OgRows.valid g ifc own ph) = true := by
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
    nextFrame function_12 (
    by rfl)))))))))))))
end Core0.OgTempIs

namespace Core0.OgTempIsBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 8)),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeExpr (.call 3 []))]) (.ignore 11)),
    (.perform (.watch 1 (0, []) []) 12),
    (.declare 2 13),
    (.eval (.call 5 [(.takeExpr (.call 0 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (2, [])) 14)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 15),
    (.perform (.touch 1) 16),
    (.perform (.last 1) 17),
    (.perform (.last 1) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_8 : List Row8 := [
    (((13, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_0 : List Row8 := [
    (((19, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((20, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((21, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((22, [(.record (.int true) (.record (.unit true) (.int true)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [(.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [(.byTake, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgTempIsBad

namespace Core0.OgTempScrutinee
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (2)))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (2, [])) 10)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (2, [.Snd, .Snd, .Snd, .Fst])) 11)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (2, [.Snd, .Snd, .Snd, .Snd])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 3 15),
    (.declare 4 16),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 17)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 18 21)),
    (.openRegion .block 19),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 20)),
    (.fallTo 32),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 22 25))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 24)),
    (.fallTo 32),
    (.openRegion .block 26),
    (.declare 1 27),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd, .Snd, .Fst])))) (.store (.Owner (1, [])) 28)),
    (.declare 2 29),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (2, [])) 30)),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 31)),
    (.fallTo 32),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 34),
    (.declare 0 35),
    (.declare 3 36),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 37)),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (0, [])) 38)),
    (.declare 4 39),
    (.declare 5 40),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (5, [])) 41)),
    (.eval (.call 0 [(.lend (.Owner (5, [])))]) (.store (.Owner (4, [])) 42)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 43 48)),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.declare 1 45),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd, .Snd, .Fst])))) (.store (.Owner (1, [])) 46)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 47)),
    (.fallTo 48),
    (.declare 2 49),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (2, [])) 50)),
    (.declare 6 51),
    (.eval (.atom (.move (2, []))) (.store (.Owner (6, [])) 52)),
    (.eval (.call 5 [(.lend (.Owner (6, [])))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (0, [])) 55)),
    (.fallTo 58),
    (.openRegion .block 57),
    (.fallTo 58),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 59),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), [])),
    (((14, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((22, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((32, [(.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((28, [(.int false), (.int true), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((30, [(.int false), (.int true), (.int true), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((31, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((33, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), [])),
    (((34, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((41, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((46, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((55, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((60, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((61, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((62, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((63, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ())))))) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ())))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ())))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))), (.int ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))), (.int ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ())))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24),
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

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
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
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 2 = true := by rfl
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
end Core0.OgTempScrutinee

namespace Core0.OgTempScrutineeBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 9)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 11),
    (.declare 3 12),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 13)),
    (.declare 0 14),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 15)),
    (.perform (.watch 1 (0, []) []) 16),
    (.declare 4 17),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 18)),
    (.eval (.call 7 [(.lend (.Owner (4, [])))]) (.test 19 21)),
    (.openRegion .block 20),
    (.fallTo 28),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 2 23),
    (.perform (.touch 1) 24),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 25)),
    (.perform (.last 1) 26),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 27),
    (.fallTo 28),
    (.perform (.last 1) 29),
    (.perform (.last 1) 30),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int true) (.record (.int true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.int false), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((10, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((11, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int false), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_0 : List Row8 := [
    (((31, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((32, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((33, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((34, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((35, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.unit ())))) [(.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgTempScrutineeBad

namespace Core0.OgTempScrutineeCapture
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.declare 2 6),
    (.openRegion .block 7),
    (.openRegion .block 8),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 9)),
    (.fallTo 10),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.unit ()))))) (.store (.Owner (2, [])) 11)),
    (.fallTo 12),
    (.eval (.call 4 [(.lend (.Owner (2, [])))]) (.test 13 20)),
    (.openRegion .block 14),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 15)),
    (.openRegion .block 16),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 17)),
    (.fallTo 18),
    (.perform (.last 2) 19),
    (.fallTo 22),
    (.openRegion .block 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.perform (.last 2) 23),
    (.perform (.last 2) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((6, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((7, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((10, [(.int true), (.unit false), (.record (.int false) (.record (.unit false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((11, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((12, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((13, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((20, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((14, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((21, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_16 : List Row8 := [
    (((22, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((23, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.unit false), (.record (.int true) (.record (.unit true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((25, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((27, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((28, [(.record (.int false) (.record (.unit false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.record (.int ()) (.record (.unit ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgTempScrutineeCapture

namespace Core0.OgTextBuiltin
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.copyInt (.Via 0 []))) (.test 4 8)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (2, [])) 6)),
    (.eval (.call 4 [(.lend (.Via 1 []))]) (.store (.Owner (2, [.Snd, .Snd])) 7)),
    (.fallTo 11),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (2, [])) 10)),
    (.fallTo 11),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 1 14),
    (.declare 2 15),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 16)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 20 17)),
    (.openRegion .block 18),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))])), (.takeLiteral (.int (3)))]) (.store (.Owner (2, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (1, [])) 21)),
    (.eval (.atom (.move (1, []))) .give)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.declare 4 24),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 25)),
    (.declare 1 26),
    (.eval (.call 6 []) (.store (.Owner (1, [])) 27)),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 28)),
    (.perform (.watch 2 (1, []) []) 29),
    (.declare 3 30),
    (.perform (.touch 2) 31),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 32)),
    (.perform (.touch 2) 33),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 34 37)),
    (.openRegion .block 35),
    (.eval (.call 8 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 36)),
    (.fallTo 37),
    (.perform (.last 2) 38),
    (.declare 5 39),
    (.eval (.call 8 [(.lend (.Owner (3, []))), (.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (5, [])) 40)),
    (.perform (.last 2) 41),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 43),
    (.declare 3 44)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 45)),
    (.declare 0 46),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 47)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeExpr (.call 6 []))]) (.ignore 48)),
    (.declare 1 49),
    (.declare 4 50),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [])) 51)),
    (.eval (.call 0 [(.lend (.Owner (4, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 52)),
    (.declare 2 53),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (2, [])) 54)),
    (.eval (.call 10 [(.lend (.Owner (1, [])))]) (.ignore 55)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 56),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 57)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((10, [(.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((12, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((18, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((23, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((27, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((28, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_2_8 : List Row8 := [
    (((30, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((31, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((32, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((33, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((34, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((37, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((35, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((38, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((36, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((39, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((40, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((41, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((42, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((43, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((44, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((45, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((46, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((47, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((48, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((49, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((50, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((51, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((52, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((53, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((54, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((55, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((56, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((57, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((58, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((59, [(.int true), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((60, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((61, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((62, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((63, [(.int false), (.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((64, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [(.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.record (.unit ()) (.int ()))), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 59), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0 ++ table_3_8),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 1 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 1 = true := by rfl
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
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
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
end Core0.OgTextBuiltin

namespace Core0.OgTextBuiltinBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 8)),
    (.declare 3 9),
    (.perform (.touch 1) 10),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 11)),
    (.perform (.last 1) 12),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 14),
    (.eval (.call 0 []) (.ignore 15)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((13, []), []), (([], []), [])),
    (((14, []), [((.lOpen .block), [])]), (([], []), [])),
    (((15, []), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((16, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((17, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((18, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18)]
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
  (table_4_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgTextBuiltinBad

namespace Core0.OgTextCompare
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.declare 3 6),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 7)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 11 8)),
    (.openRegion .block 9),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 10)),
    (.fallTo 11),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 [.Fst]))])), (.takeExpr (.call 5 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 [.Snd]))]))]) (.store (.Owner (2, [])) 16)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 18),
    (.declare 2 19),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 20)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 5 23),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 24)),
    (.declare 3 25),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 26)),
    (.openRegion (.iter 26 26) 27),
    (.eval (.call 7 [(.lend (.Via 0 []))]) (.test 28 35)),
    (.openRegion .block 29),
    (.eval (.call 5 [(.lend (.Via 1 [])), (.lend (.Via 2 []))]) (.test 30 33)),
    (.openRegion .block 31),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (3, [])) 32)),
    (.fallTo 33),
    (.fallTo 34),
    (.continueLoop),
    (.fallTo 36),
    (.eval (.atom (.copyInt (.Owner (3, [])))) .give),
    (.openRegion .block 38),
    (.declare 6 39),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 40)),
    (.declare 0 41),
    (.eval (.call 8 []) (.store (.Owner (0, [.Fst])) 42)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 43)),
    (.declare 1 44)]

def code_44 : List Node := [
    (.eval (.call 8 []) (.store (.Owner (1, [.Fst])) 45)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd])) 46)),
    (.perform (.watch 2 (0, [.Fst]) []) 47),
    (.declare 3 48),
    (.eval (.call 8 []) (.store (.Owner (3, [])) 49)),
    (.eval (.call 9 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.ignore 50)),
    (.declare 4 51),
    (.perform (.touch 2) 52),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst]))), (.lend (.Owner (6, [])))]) (.store (.Owner (4, [])) 53)),
    (.declare 5 54),
    (.perform (.touch 2) 55),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (0, [.Fst]))), (.lend (.Owner (6, [])))]) (.store (.Owner (5, [])) 56)),
    (.perform (.touch 2) 57),
    (.eval (.call 0 [(.lend (.Owner (0, [.Fst])))]) (.ignore 58)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 59)),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 60),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 61),
    (.perform (.last 2) 62),
    (.perform (.last 2) 63),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((8, [(.int false), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((21, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((35, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((30, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((33, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((31, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), [])),
    (((32, [(.int false), (.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((37, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((38, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((39, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((40, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((41, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((42, [(.record (.int true) (.int false)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((43, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((44, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((45, [(.record (.int true) (.int true)), (.record (.int true) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((46, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((47, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((48, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((49, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((50, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((51, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((52, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []))]

def table_4_16 : List Row8 := [
    (((53, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((54, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((55, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((56, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((57, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((58, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((59, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((60, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []))]

def table_4_24 : List Row8 := [
    (((61, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])),
    (((62, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((63, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((64, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((65, [(.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((66, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((67, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((68, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8),
  (table_4_0 ++ table_4_8 ++ table_4_16 ++ table_4_24),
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

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 1 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (by rfl))))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 5 = true := by rfl
theorem frame_4_25 : segment (rows evidence 4) (check g own ph evidence 4) 25 2 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (
    OgRows.advance frame_4_25 (by rfl))))))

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
  rfl
end Core0.OgTextCompare

namespace Core0.OgTextCompareBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 8)),
    (.perform (.touch 1) 9),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.test 10 12)),
    (.openRegion .block 11),
    (.fallTo 12),
    (.perform (.last 1) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((15, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((16, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((17, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgTextCompareBad
