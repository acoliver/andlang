import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgStaticText
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 7 14)),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 11)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (1, [.Snd, .Snd, .Snd, .Fst])) 12)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd, .Snd, .Snd, .Snd])) 13)),
    (.eval (.atom (.move (1, []))) .give),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.test 15 19)),
    (.openRegion .block 16),
    (.declare 2 17),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 20),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (3, [])) 21)),
    (.eval (.atom (.move (3, []))) .give)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Fst])))) .give),
    (.openRegion .block 25),
    (.declare 1 26),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (2)))]) (.test 27 32)),
    (.openRegion .block 28),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [.Snd, .Fst, .Fst])) 30)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (1, [.Snd, .Fst, .Snd])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))) (.store (.Owner (1, [])) 34)),
    (.fallTo 35),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 39)),
    (.declare 1 40),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 41)),
    (.declare 7 42),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (7, [])) 43)),
    (.openRegion (.iter 43 43) 44)]

def code_44 : List Node := [
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.lend (.Owner (7, [])))]) (.test 45 61)),
    (.openRegion .block 46),
    (.declare 8 47),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (8, [])) 48)),
    (.eval (.call 6 [(.lend (.Owner (8, [])))]) (.test 49 58)),
    (.openRegion .block 50),
    (.perform (.watch 7 (8, [.Snd, .Snd]) [.Fst]) 51),
    (.perform (.watch 8 (8, [.Snd, .Snd]) [.Snd, .Fst]) 52),
    (.perform (.watch 9 (8, [.Snd, .Snd]) [.Snd, .Snd]) 53),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeExpr (.call 5 [(.lend (.Owner (8, [.Snd, .Snd, .Snd, .Fst]))), (.takeExpr (.call 7 [(.lend (.Owner (8, [.Snd, .Snd, .Fst])))]))]))]) (.store (.Owner (0, [])) 54)),
    (.perform (.last 7) 55),
    (.perform (.last 8) 56),
    (.perform (.last 9) 57),
    (.fallTo 58),
    (.fallTo 59),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 60)),
    (.continueLoop),
    (.fallTo 62),
    (.perform (.last 7) 63),
    (.perform (.last 8) 64),
    (.perform (.last 9) 65),
    (.declare 3 66)]

def code_66 : List Node := [
    (.declare 9 67),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (9, [])) 68)),
    (.eval (.call 3 [(.lend (.Owner (9, [])))]) (.store (.Owner (3, [])) 69)),
    (.eval (.call 9 [(.lend (.Owner (3, [])))]) (.test 70 75)),
    (.openRegion .block 71),
    (.declare 4 72),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd, .Fst, .Snd])))) (.store (.Owner (4, [])) 73)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (0, [])) 74)),
    (.fallTo 75),
    (.declare 5 76),
    (.declare 10 77),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (10, [])) 78)),
    (.eval (.call 0 [(.lend (.Owner (10, [])))]) (.store (.Owner (5, [])) 79)),
    (.declare 6 80),
    (.declare 11 81),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (11, [])) 82)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (11, [.Snd, .Fst])) 83)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (11, [.Snd, .Snd])) 84)),
    (.eval (.call 2 [(.takeMove (11, []))]) (.store (.Owner (6, [])) 85)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (0, [])) 86)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 87),
    (.perform (.last 7) 88)]

def code_88 : List Node := [
    (.perform (.last 8) 89),
    (.perform (.last 9) 90),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((16, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((13, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, [(.record (.int true) (.record (.int true) (.int true)))]), []), (([], []), [])),
    (((23, [(.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((24, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), [])),
    (((25, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((27, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((32, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((34, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((35, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((37, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((38, [(.int false), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((44, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((64, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (8, [.Snd, .Snd]))))], [(7, [.Fst])]), []))]

def table_4_24 : List Row8 := [
    (((60, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (8, [.Snd, .Snd])))), (8, (.loan (.loc (8, [.Snd, .Snd]))))], [(8, [.Snd, .Fst]), (7, [.Fst])]), [])),
    (((68, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (8, [.Snd, .Snd])))), (8, (.loan (.loc (8, [.Snd, .Snd])))), (9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd]), (8, [.Snd, .Fst]), (7, [.Fst])]), [])),
    (((69, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (8, [.Snd, .Snd])))), (8, (.loan (.loc (8, [.Snd, .Snd])))), (9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd]), (8, [.Snd, .Fst]), (7, [.Fst])]), [])),
    (((70, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_32 : List Row8 := [
    (((75, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (8, [.Snd, .Snd])))), (9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd]), (8, [.Snd, .Fst])]), [])),
    (((71, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((76, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([(9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd])]), [])),
    (((72, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((77, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_40 : List Row8 := [
    (((73, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((78, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((74, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int true), (.int false), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((79, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((80, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((81, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((82, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((83, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_48 : List Row8 := [
    (((84, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int false), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((85, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((86, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((87, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((88, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((89, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((90, [(.int true), (.int true), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false))))), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((91, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((92, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((93, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((94, [(.int false), (.int false)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((95, [(.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ())))))) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ())))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byTake, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))) [(.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.unit ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 91), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 92), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 93), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 94), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 95)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0),
  (table_3_0 ++ table_3_8),
  (table_4_0 ++ table_4_8 ++ table_4_16 ++ table_4_24 ++ table_4_32 ++ table_4_40 ++ table_4_48),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 2 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 2 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (by rfl)))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 5 = true := by rfl
theorem frame_4_25 : segment (rows evidence 4) (check g own ph evidence 4) 25 5 = true := by rfl
theorem frame_4_30 : segment (rows evidence 4) (check g own ph evidence 4) 30 5 = true := by rfl
theorem frame_4_35 : segment (rows evidence 4) (check g own ph evidence 4) 35 5 = true := by rfl
theorem frame_4_40 : segment (rows evidence 4) (check g own ph evidence 4) 40 5 = true := by rfl
theorem frame_4_45 : segment (rows evidence 4) (check g own ph evidence 4) 45 5 = true := by rfl
theorem frame_4_50 : segment (rows evidence 4) (check g own ph evidence 4) 50 5 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (
    OgRows.advance frame_4_25 (
    OgRows.advance frame_4_30 (
    OgRows.advance frame_4_35 (
    OgRows.advance frame_4_40 (
    OgRows.advance frame_4_45 (
    OgRows.advance frame_4_50 (by rfl)))))))))))

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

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
end Core0.OgStaticText

namespace Core0.OgStaticTextBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (120)))) (.store (.Owner (1, [])) 4)),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.ignore 5)),
    (.declare 2 6),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 11)),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 2 15),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [.Fst])) 16)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [.Snd])) 17)),
    (.perform (.touch 1) 18),
    (.perform (.inspect (.copyInt (.Owner (2, [.Snd])))) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((8, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_8 : List Row8 := [
    (((16, [(.int true), (.unit false), (.record (.int true) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_0 : List Row8 := [
    (((22, [(.int false), (.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)]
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
end Core0.OgStaticTextBad

namespace Core0.OgStoreHeld
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 4 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 8)),
    (.declare 2 9),
    (.eval (.call 5 []) (.store (.Owner (2, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 12 22)),
    (.openRegion .block 13),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Via 1 []))]) (.test 14 20)),
    (.openRegion .block 15),
    (.declare 5 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 17)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (5, [])) 18)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeMove (5, []))]) (.ignore 19)),
    (.fallTo 20),
    (.fallTo 21),
    (.continueLoop)]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 25),
    (.declare 4 26),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 27)),
    (.declare 2 28),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 29)),
    (.openRegion (.iter 29 29) 30),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 31 35)),
    (.openRegion .block 32),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (2, [])) 33)),
    (.fallTo 34),
    (.continueLoop),
    (.fallTo 36),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 38),
    (.declare 0 39),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 40)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3)))]) (.ignore 41)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (7)))]) (.ignore 42)),
    (.declare 1 43),
    (.eval (.atom (.lit (.int (6)))) (.store (.Owner (1, [])) 44))]

def code_44 : List Node := [
    (.declare 2 45),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [])) 46)),
    (.declare 5 47),
    (.declare 4 48),
    (.borrow .Shared (.Owner (0, [])) 49),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 50)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 51)),
    (.endChild 52),
    (.fallTo 53),
    (.eval (.atom (.move (5, []))) (.store (.Owner (0, [])) 54)),
    (.declare 3 55),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 56)),
    (.declare 7 57),
    (.declare 6 58),
    (.borrow .Shared (.Owner (0, [])) 59),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (6, [])) 60)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 61)),
    (.endChild 62),
    (.fallTo 63),
    (.eval (.atom (.move (7, []))) (.store (.Owner (3, [])) 64)),
    (.eval (.call 6 [(.lend (.Owner (0, [])))]) (.ignore 65)),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((22, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((17, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.int false), (.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((30, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((31, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((35, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((33, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.int true), (.unit false), (.int true)]), [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((37, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((38, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((39, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((45, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((53, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((61, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((67, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((68, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((69, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((70, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 3 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (by rfl)))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 5 = true := by rfl
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 5 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (
    OgRows.advance frame_3_25 (by rfl))))))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgStoreHeld

namespace Core0.OgStoreHeldBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 8)),
    (.eval (.call 5 [(.lend (.Via 1 [])), (.takeLiteral (.int (0)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.ignore 11)),
    (.fallTo 12),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 16)),
    (.declare 0 17),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 18)),
    (.perform (.watch 1 (0, []) []) 19),
    (.declare 6 20),
    (.declare 3 21),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 22))]

def code_22 : List Node := [
    (.declare 4 23),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [])) 24)),
    (.declare 5 25),
    (.perform (.touch 1) 26),
    (.borrow .Shared (.Owner (0, [])) 27),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 28)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (6, [])) 29)),
    (.endChild 30),
    (.fallTo 31),
    (.eval (.atom (.move (6, []))) (.store (.Owner (0, [])) 32)),
    (.perform (.touch 1) 33),
    (.perform (.last 1) 34),
    (.perform (.last 1) 35),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((13, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((14, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.int false), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((17, [(.int false), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((20, [(.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_8 : List Row8 := [
    (((21, [(.int true), (.unit false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((22, [(.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((23, [(.int true), (.unit false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((24, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((25, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((27, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((28, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_16 : List Row8 := [
    (((29, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((30, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((31, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_0 : List Row8 := [
    (((36, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((37, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((38, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((39, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((40, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgStoreHeldBad

namespace Core0.OgStrName
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 8)),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.perform (.watch 1 (0, []) []) 11),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.perform (.touch 1) 13),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 14)),
    (.perform (.last 1) 15),
    (.perform (.last 1) 16),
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
    (((5, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((18, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((19, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgStrName

namespace Core0.OgStrParam
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.declare 2 4),
    (.declare 3 5),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 6)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 11)),
    (.declare 0 12),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (3, []) []) 14),
    (.declare 4 15),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [])) 16)),
    (.perform (.touch 1) 17),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 18)),
    (.perform (.last 1) 19),
    (.declare 5 20),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (5, [])) 21)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 22))]

def code_22 : List Node := [
    (.declare 2 23),
    (.declare 6 24),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (6, [])) 25)),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 26)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 27),
    (.eval (.call 6 [(.lend (.Owner (0, [])))]) (.ignore 28)),
    (.declare 7 29),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (7, [])) 30)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (7, [])))]) (.ignore 31)),
    (.perform (.last 1) 32),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((8, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), []))]

def table_1_8 : List Row8 := [
    (((16, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((19, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((24, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((25, [(.int true), (.unit false), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((26, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((27, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((28, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((29, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((30, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((31, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((32, [(.int true), (.unit false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((33, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((34, [(.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((35, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((36, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((37, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37)]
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

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (by rfl))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (by rfl)))))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgStrParam

namespace Core0.OgStrResult
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.returnView 0 []),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.ignore 13)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true), (.int true)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((10, [(.int true), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int true)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((15, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((16, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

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
  rfl
end Core0.OgStrResult

namespace Core0.OgTakeLiteral
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 7 3),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [.Fst])))]) (.store (.Owner (7, [])) 6)),
    (.fallTo 28),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 8 15)),
    (.openRegion .block 9),
    (.declare 4 10),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (4, [])) 11)),
    (.declare 8 12),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (8, [])) 13)),
    (.eval (.call 4 [(.lend (.Owner (8, []))), (.lend (.Owner (2, [.Snd])))]) (.store (.Owner (7, [])) 14)),
    (.fallTo 28),
    (.openRegion .block 16),
    (.declare 5 17),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Snd, .Fst])))) (.store (.Owner (5, [])) 18)),
    (.declare 6 19),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (6, [])) 20)),
    (.eval (.call 4 [(.lend (.Owner (6, []))), (.lend (.Owner (3, [])))]) (.test 21 24)),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (7, [])) 23)),
    (.fallTo 27),
    (.openRegion .block 25),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (7, [])) 26)),
    (.fallTo 27),
    (.fallTo 28),
    (.eval (.atom (.move (7, []))) .give),
    (.openRegion .block 30),
    (.declare 1 31),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.test 32 35)),
    (.openRegion .block 33),
    (.eval (.atom (.copyInt (.Owner (0, [.Fst])))) (.store (.Owner (1, [])) 34)),
    (.fallTo 38),
    (.openRegion .block 36),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 37)),
    (.fallTo 38),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 40),
    (.declare 5 41),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 42)),
    (.declare 2 43),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 44))]

def code_44 : List Node := [
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0)))))))]) (.ignore 45)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.record (.int (2)) (.record (.unit ()) (.record (.int (0)) (.record (.int (3)) (.int (1)))))))]) (.ignore 46)),
    (.declare 3 47),
    (.eval (.call 0 [(.takeLiteral (.record (.int (1)) (.record (.unit ()) (.record (.int (2)) (.record (.int (0)) (.int (0))))))), (.takeExpr (.call 9 [(.takeExpr (.call 8 [(.lend (.Owner (5, []))), (.takeLiteral (.int (2)))])), (.takeLiteral (.int (1)))])), (.takeLiteral (.record (.int (1)) (.int (2)))), (.takeExpr (.call 10 [(.takeExpr (.call 8 [(.lend (.Via 1 [])), (.takeLiteral (.int (3)))]))]))]) (.store (.Owner (3, [])) 48)),
    (.declare 4 49),
    (.eval (.call 0 [(.takeLiteral (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.record (.int (0)) (.int (0))))))), (.takeExpr (.call 11 [(.lend (.Via 1 []))])), (.takeLiteral (.record (.int (0)) (.int (0)))), (.takeExpr (.call 8 [(.lend (.Via 1 [])), (.takeLiteral (.int (2)))]))]) (.store (.Owner (4, [])) 50)),
    (.declare 6 51),
    (.eval (.call 9 [(.takeExpr (.call 9 [(.takeExpr (.call 4 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))])), (.takeExpr (.call 10 [(.takeExpr (.call 11 [(.lend (.Owner (2, [])))]))]))])), (.takeExpr (.call 1 [(.takeLiteral (.record (.int (4)) (.int (1))))]))]) (.store (.Owner (6, [])) 52)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 56)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5)))]) (.ignore 57)),
    (.declare 1 58),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 59)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 60)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((12, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((24, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((25, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((26, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((27, [(.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true))))), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((29, [(.record (.int true) (.int true)), (.int false)]), []), (([], []), [])),
    (((30, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((32, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((35, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((33, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((36, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((34, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((37, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((38, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((39, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((40, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((42, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((43, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((44, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((45, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((46, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((47, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((48, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((49, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((50, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((51, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]), (([], []), [])),
    (((52, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((53, [(.int false), (.int false)]), []), (([], []), [])),
    (((54, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((55, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((61, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((62, [(.record (.int false) (.record (.unit false) (.record (.int false) (.record (.int false) (.int false)))))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((63, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((64, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.record (.int true) (.int true)))))]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((65, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((66, [(.int true), (.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((67, [(.int true)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((68, [(.int false)]), []), (([], []), []))]

def table_12_0 : List Row8 := [
    (((69, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ())))))), (.byTake, (.int ())), (.byTake, (.record (.int ()) (.int ()))), (.byTake, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.record (.int ()) (.int ()))))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0),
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
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 5 = true := by rfl
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (
    OgRows.advance frame_0_25 (by rfl))))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 4 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (by rfl)))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 3 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgTakeLiteral

namespace Core0.OgTakeLiteralBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (0, [])))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 10)),
    (.declare 1 11),
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.call 7 [(.takeExpr (.call 0 [(.takeExpr (.call 7 [(.takeExpr (.call 6 [(.takeExpr (.call 4 [(.lend (.Owner (0, [])))]))])), (.takeLiteral (.int (1)))]))])), (.takeExpr (.call 4 [(.lend (.Owner (1, [])))]))]) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.eval (.call 2 []) (.ignore 17)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int true)]), []), (([], []), [])),
    (((2, [(.int true)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int true), (.int false)]), []), (([], []), [])),
    (((4, [(.int true), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((15, []), []), (([], []), [])),
    (((16, []), [((.lOpen .block), [])]), (([], []), [])),
    (((17, []), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((18, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((19, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((20, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((21, [(.int true), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21)]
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
end Core0.OgTakeLiteralBad
