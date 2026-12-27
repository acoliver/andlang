import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgWhileLogic
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (48)))])), (.takeExpr (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (57)))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.declare 3 10),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeExpr (.call 7 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 4 14),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 15)),
    (.eval (.call 0 [(.lend (.Owner (4, [])))]) (.store (.Owner (3, [])) 16)),
    (.fallTo 17),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 18 22)),
    (.openRegion .block 19),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 20)),
    (.fallTo 21),
    (.continueLoop)]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 25),
    (.declare 3 26),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 27)),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 29)),
    (.openRegion (.iter 29 29) 30),
    (.declare 4 31),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeExpr (.call 7 [(.lend (.Via 0 []))]))]) (.store (.Owner (4, [])) 32)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 33 36)),
    (.openRegion .block 34),
    (.eval (.call 8 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (4, [])) 35)),
    (.fallTo 36),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 37 41)),
    (.openRegion .block 38),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 39)),
    (.fallTo 40),
    (.continueLoop),
    (.fallTo 42),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.declare 2 45),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 46)),
    (.openRegion (.iter 46 46) 47),
    (.declare 3 48),
    (.eval (.call 6 [(.takeExpr (.call 7 [(.lend (.Via 0 []))])), (.takeLiteral (.int (0)))]) (.store (.Owner (3, [])) 49)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 50 65)),
    (.openRegion .block 51),
    (.declare 4 52),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (4, [])) 53)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 63 54)),
    (.openRegion .block 55),
    (.declare 5 56),
    (.eval (.call 6 [(.takeExpr (.call 7 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1)))]) (.store (.Owner (5, [])) 57)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 58 61)),
    (.openRegion .block 59),
    (.eval (.call 8 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.store (.Owner (5, [])) 60)),
    (.fallTo 61),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (4, [])) 62)),
    (.fallTo 63),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (3, [])) 64)),
    (.fallTo 65),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 66 71))]

def code_66 : List Node := [
    (.openRegion .block 67),
    (.eval (.call 9 [(.lend (.Via 0 []))]) (.ignore 68)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 69)),
    (.fallTo 70),
    (.continueLoop),
    (.fallTo 72),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 74),
    (.declare 2 75),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 76)),
    (.declare 0 77),
    (.eval (.call 10 []) (.store (.Owner (0, [])) 78)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 79)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5)))]) (.ignore 80)),
    (.declare 1 81),
    (.declare 3 82),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 83)),
    (.eval (.call 1 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 84)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 85),
    (.declare 4 86),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (4, [])) 87)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.ignore 88))]

def code_88 : List Node := [
    (.declare 5 89),
    (.eval (.atom (.lit (.int (9)))) (.store (.Owner (5, [])) 90)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 91)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((17, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((20, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((30, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((31, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((32, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((33, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((38, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((42, [(.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((39, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), [])),
    (((40, [(.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((43, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((44, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((45, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((46, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((47, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((48, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((49, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((50, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((65, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((51, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((66, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((71, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((52, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((67, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((72, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((53, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((68, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((63, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((54, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((69, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((64, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((55, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((70, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((56, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((57, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((58, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((61, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((59, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((62, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((60, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((73, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((74, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((75, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((76, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((77, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((78, [(.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((79, [(.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((80, [(.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((81, [(.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((82, [(.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((83, [(.int true), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((84, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((85, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((86, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((87, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((88, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((89, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((90, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((91, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((92, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((93, [(.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((94, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((95, [(.int false), (.int false)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((96, [(.int false)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((97, []), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((98, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 92), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 93), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 94), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 95), ((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 96), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 97), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 98)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24),
  (table_4_0 ++ table_4_8 ++ table_4_16),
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
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 4 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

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

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 4 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (by rfl))))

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
end Core0.OgWhileLogic

namespace Core0.OgWhileLogicBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeExpr (.call 2 []))]) (.ignore 7)),
    (.perform (.watch 2 (1, []) []) 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.declare 5 12),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 0 []))]) (.store (.Owner (5, [])) 13)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 14 20)),
    (.openRegion .block 15),
    (.declare 6 16),
    (.perform (.touch 2) 17),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 18)),
    (.eval (.call 4 [(.lend (.Owner (6, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (5, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 21 26)),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeExpr (.call 2 []))]) (.ignore 23)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 24)),
    (.fallTo 25),
    (.continueLoop),
    (.fallTo 27),
    (.perform (.last 2) 28),
    (.perform (.last 2) 29),
    (.eval (.atom (.copyInt (.Owner (3, [])))) .give),
    (.openRegion .block 31),
    (.declare 0 32),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (0, [])) 33)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 34)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((10, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((11, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((12, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((13, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((14, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((20, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((15, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_0_16 : List Row8 := [
    (((21, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((26, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((16, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((22, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((27, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((17, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((28, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_0_24 : List Row8 := [
    (((29, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_1_0 : List Row8 := [
    (((30, [(.int false)]), []), (([], []), [])),
    (((31, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((32, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((35, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((36, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((37, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((38, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((39, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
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
end Core0.OgWhileLogicBad
