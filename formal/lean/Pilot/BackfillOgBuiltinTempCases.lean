import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgBuiltinTemp
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 4)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.test 5 8)),
    (.openRegion .block 6),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.fallTo 8),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 3 11),
    (.eval (.call 0 [(.lend (.Via 1 [.Snd]))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (3, [])))]) (.ignore 13)),
    (.declare 4 14),
    (.perform (.inspect (.copyInt (.Via 1 [.Fst]))) 15),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 16)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (4, [])))]) (.ignore 17)),
    (.declare 5 18),
    (.eval (.atom (.lit (.int (120)))) (.store (.Owner (5, [])) 19)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (5, [])))]) (.ignore 20)),
    (.declare 2 21),
    (.declare 8 22)]

def code_22 : List Node := [
    (.declare 6 23),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 24)),
    (.declare 7 25),
    (.borrow .Shared (.Via 0 []) 26),
    (.eval (.call 0 [(.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 27)),
    (.eval (.call 9 [(.lend (.Via 1 [])), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 28)),
    (.endChild 29),
    (.fallTo 30),
    (.eval (.atom (.move (8, []))) (.store (.Owner (2, [])) 31)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 32 37)),
    (.openRegion .block 33),
    (.declare 9 34),
    (.eval (.atom (.lit (.int (121)))) (.store (.Owner (9, [])) 35)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (9, [])))]) (.ignore 36)),
    (.fallTo 37),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 39),
    (.eval (.call 4 []) (.ignore 40)),
    (.declare 0 41),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 42)),
    (.declare 1 43),
    (.eval (.call 5 []) (.store (.Owner (1, [.Fst])) 44))]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [.Snd])) 45)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 46)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 47),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 49),
    (.declare 1 50),
    (.eval (.call 10 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 51)),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 52)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 56)),
    (.declare 1 57),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 58)),
    (.eval (.call 11 [(.lend (.Owner (1, []))), (.takeExpr (.call 5 []))]) (.ignore 59)),
    (.declare 2 60),
    (.declare 5 61),
    (.declare 4 62),
    (.borrow .Shared (.Owner (0, [])) 63),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 64)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 65)),
    (.endChild 66)]

def code_66 : List Node := [
    (.fallTo 67),
    (.eval (.atom (.move (5, []))) (.store (.Owner (2, [])) 68)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 69 74)),
    (.openRegion .block 70),
    (.declare 6 71),
    (.eval (.atom (.lit (.int (122)))) (.store (.Owner (6, [])) 72)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.ignore 73)),
    (.fallTo 74),
    (.declare 3 75),
    (.declare 8 76),
    (.declare 7 77),
    (.borrow .Shared (.Owner (1, [])) 78),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 79)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 80)),
    (.endChild 81),
    (.fallTo 82),
    (.eval (.atom (.move (8, []))) (.store (.Owner (3, [])) 83)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 84),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 85),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_88 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((9, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((17, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((25, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((27, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((28, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int false) (.int false)), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((32, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((37, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((34, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((35, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((36, [(.int false), (.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((38, [(.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((39, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((40, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((41, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((46, [(.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((48, [(.int false), (.int false)]), []), (([], []), [])),
    (((49, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((50, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((51, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((52, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((53, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((54, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((55, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((61, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((69, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((74, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((70, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((75, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((71, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((76, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((72, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((77, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_24 : List Row8 := [
    (((73, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((78, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((79, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((80, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int true), (.int true)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((81, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((82, [(.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((83, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((84, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_32 : List Row8 := [
    (((85, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((86, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((87, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((88, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((89, [(.int false), (.int false)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((90, [(.int false), (.int false)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((91, [(.int false)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((92, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ())), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 86), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 87), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 88), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 89), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 90), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 91), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 92)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0 ++ table_4_8 ++ table_4_16 ++ table_4_24 ++ table_4_32),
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

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (by rfl))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (by rfl))))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 5 = true := by rfl
theorem frame_4_25 : segment (rows evidence 4) (check g own ph evidence 4) 25 5 = true := by rfl
theorem frame_4_30 : segment (rows evidence 4) (check g own ph evidence 4) 30 3 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (
    OgRows.advance frame_4_25 (
    OgRows.advance frame_4_30 (by rfl)))))))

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
end Core0.OgBuiltinTemp

namespace Core0.OgBuiltinTempBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 3 [(.lend (.Owner (3, [])))]) (.test 6 11)),
    (.openRegion .block 7),
    (.declare 1 8),
    (.eval (.atom (.move (3, [.Snd, .Snd]))) (.store (.Owner (1, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 10)),
    (.fallTo 14),
    (.openRegion .block 12),
    (.eval (.call 4 []) (.store (.Owner (2, [])) 13)),
    (.fallTo 14),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 0 17),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 18)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeExpr (.call 4 []))]) (.ignore 19)),
    (.declare 1 20),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 21)),
    (.declare 2 22)]

def code_22 : List Node := [
    (.declare 4 23),
    (.declare 3 24),
    (.borrow .Shared (.Owner (0, [])) 25),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 26)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 27)),
    (.endChild 28),
    (.fallTo 29),
    (.eval (.atom (.move (4, []))) (.store (.Owner (2, [])) 30)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 31),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((12, [(.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.int false), (.record (.int true) (.record (.unit true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.record (.int true) (.record (.unit true) (.int false)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((15, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((23, [(.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((32, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((33, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((34, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((35, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((36, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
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
end Core0.OgBuiltinTempBad

namespace Core0.OgCallView
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.returnView 0 [.Fst]),
    (.openRegion .block 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 10)),
    (.declare 1 11),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 14)),
    (.openRegion (.iter 14 14) 15),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 4 [(.lend (.Via 0 [.Snd, .Fst]))]))]) (.test 16 23)),
    (.openRegion .block 17),
    (.declare 3 18),
    (.eval (.atom (.copyInt (.Owner (4, [.Fst])))) (.store (.Owner (3, [])) 19)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 20)),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 21)),
    (.fallTo 22)]

def code_22 : List Node := [
    (.continueLoop),
    (.fallTo 24),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 28)),
    (.declare 5 29),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 30)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (5, [.Fst])) 31)),
    (.eval (.call 8 []) (.store (.Owner (5, [.Snd])) 32)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 33)),
    (.declare 6 34),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 35)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (6, [.Fst])) 36)),
    (.eval (.call 8 []) (.store (.Owner (6, [.Snd])) 37)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 38)),
    (.declare 1 39),
    (.eval (.atom (.lit (.int (7)))) (.store (.Owner (1, [.Fst])) 40)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Snd])) 41)),
    (.declare 2 42),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 43)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Snd, .Fst])) 44))]

def code_44 : List Node := [
    (.eval (.call 8 []) (.store (.Owner (2, [.Snd, .Snd])) 45)),
    (.declare 3 46),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 47)),
    (.declare 4 48),
    (.declare 7 49),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (7, [])) 50)),
    (.eval (.call 10 [(.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 51)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 52),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.ignore 53)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((11, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((15, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((24, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((21, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true), (.int false), (.record (.int true) (.int true))]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((33, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.record (.int true) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((41, [(.int true), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int false) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int false))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((49, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((54, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((55, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((56, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((57, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((58, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((59, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((60, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 59), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24),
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

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 3 = true := by rfl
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
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 4 = true := by rfl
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
  · rfl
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
end Core0.OgCallView

namespace Core0.OgCallViewBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 8)),
    (.declare 6 9),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 10)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (6, [.Fst])) 11)),
    (.eval (.call 3 []) (.store (.Owner (6, [.Snd])) 12)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 13)),
    (.declare 1 14),
    (.eval (.atom (.lit (.int (7)))) (.store (.Owner (1, [.Fst])) 15)),
    (.eval (.call 3 []) (.store (.Owner (1, [.Snd])) 16)),
    (.declare 2 17),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 18)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Snd, .Fst])) 19)),
    (.eval (.call 3 []) (.store (.Owner (2, [.Snd, .Snd])) 20)),
    (.perform (.watchMut 6 (2, []) []) 21),
    (.declare 5 22)]

def code_22 : List Node := [
    (.declare 7 23),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (7, [])) 24)),
    (.eval (.call 5 [(.lend (.Owner (2, [])))]) (.store (.Owner (5, [])) 25)),
    (.perform (.lastMut 6) 26),
    (.openRegion .block 27),
    (.declare 3 28),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 29)),
    (.openRegion .block 30),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (2, [.Fst, .Fst])) 31)),
    (.fallTo 32),
    (.fallTo 33),
    (.perform (.watchMut 6 (2, []) []) 34),
    (.perform (.lastMut 6) 35),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 36),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((4, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((5, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((13, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.record (.int true) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int false))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((21, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 6 (2, []) [])])),
    (((22, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 6 (2, []) [])])),
    (((23, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 6 (2, []) [])])),
    (((24, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [(.mk 6 (2, []) [])]))]

def table_3_0 : List Row8 := [
    (((37, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((38, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((39, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.int ()), (.unit ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16),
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
end Core0.OgCallViewBad

namespace Core0.OgCallViewHoldBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.returnView 1 [.Fst]),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Fst])) 10)),
    (.eval (.call 7 []) (.store (.Owner (1, [.Snd])) 11)),
    (.declare 2 12),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 13)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd, .Fst])) 14)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd, .Snd])) 15)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 17),
    (.declare 0 18),
    (.declare 5 19),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (5, [])) 20)),
    (.eval (.call 2 [(.lend (.Owner (5, [])))]) (.store (.Owner (0, [])) 21)),
    (.declare 1 22)]

def code_22 : List Node := [
    (.declare 6 23),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (6, [])) 24)),
    (.eval (.call 2 [(.lend (.Owner (6, [])))]) (.store (.Owner (1, [])) 25)),
    (.perform (.watchMut 5 (1, []) []) 26),
    (.declare 4 27),
    (.declare 7 28),
    (.borrow .Shared (.Owner (1, [])) 29),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.store (.Owner (7, [])) 30)),
    (.endChild 31),
    (.fallTo 32),
    (.eval (.atom (.move (7, []))) (.store (.Owner (4, [])) 33)),
    (.perform (.lastMut 5) 34),
    (.openRegion .block 35),
    (.declare 2 36),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [])) 37)),
    (.openRegion .block 38),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (1, [.Fst, .Fst])) 39)),
    (.fallTo 40),
    (.fallTo 41),
    (.perform (.watchMut 5 (1, []) []) 42),
    (.perform (.lastMut 5) 43),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 44)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int true) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((15, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((16, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((17, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((24, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [(.mk 5 (1, []) [])])),
    (((27, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [(.mk 5 (1, []) [])])),
    (((28, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [(.mk 5 (1, []) [])]))]

def table_4_0 : List Row8 := [
    (((45, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((46, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((47, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((48, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((49, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))) [(.record (.int ()) (.int ())), (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 3 (by rfl)))))
end Core0.OgCallViewHoldBad

namespace Core0.OgCallViewTwo
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.returnView 1 [.Fst]),
    (.openRegion .block 8),
    (.declare 2 9),
    (.declare 3 10),
    (.borrow .Shared (.Via 1 []) 11),
    (.eval (.call 8 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 12)),
    (.endChild 13),
    (.fallTo 14),
    (.eval (.atom (.move (3, []))) (.store (.Owner (2, [])) 15)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 17),
    (.declare 1 18),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Fst])) 19)),
    (.eval (.call 9 []) (.store (.Owner (1, [.Snd])) 20)),
    (.declare 2 21),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 22))]

def code_22 : List Node := [
    (.eval (.call 9 []) (.store (.Owner (2, [.Snd, .Fst])) 23)),
    (.eval (.call 9 []) (.store (.Owner (2, [.Snd, .Snd])) 24)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 29)),
    (.eval (.call 3 [(.lend (.Owner (2, [])))]) (.store (.Owner (0, [])) 30)),
    (.declare 1 31),
    (.declare 3 32),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (3, [])) 33)),
    (.eval (.call 3 [(.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 34)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 35)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((15, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((16, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((17, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.int false)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int true) (.int true)), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((24, [(.int false), (.record (.int false) (.int false)), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((25, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), []), (([], []), [])),
    (((26, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((33, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((36, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((37, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((38, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((39, [(.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((40, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))), (.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))) [(.record (.int ()) (.int ())), (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8),
  (table_4_0 ++ table_4_8),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 4 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 4 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 1 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (by rfl)))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_2) (by rfl)) (by rfl)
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
end Core0.OgCallViewTwo

namespace Core0.OgClosureField
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [.Fst])) 4)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd])) 5)),
    (.perform (.watchMut 3 (0, []) []) 6),
    (.borrow .Shared (.Owner (0, [.Snd])) 7),
    (.perform (.lastMut 3) 8),
    (.openRegion .block 9),
    (.declare 1 10),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (1, [])) 11)),
    (.openRegion .block 12),
    (.eval (.call 2 [(.lend (.Owner (0, [.Fst])))]) (.ignore 13)),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.ignore 14)),
    (.fallTo 15),
    (.fallTo 16),
    (.endChild 17),
    (.fallTo 18),
    (.perform (.watchMut 3 (0, []) []) 19),
    (.perform (.lastMut 3) 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.int false)), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.int true)), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_1_0 : List Row8 := [
    (((21, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgClosureField

namespace Core0.OgClosureLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 6)),
    (.perform (.watchMut 3 (0, []) []) 7),
    (.openRegion (.iter 7 7) 8),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (3)))]) (.test 9 20)),
    (.openRegion .block 10),
    (.perform (.lastMut 3) 11),
    (.openRegion .block 12),
    (.openRegion .block 13),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 14)),
    (.fallTo 15),
    (.fallTo 16),
    (.perform (.watchMut 3 (0, []) []) 17),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 18)),
    (.fallTo 19),
    (.continueLoop),
    (.fallTo 21),
    (.perform (.lastMut 3) 22)]

def code_22 : List Node := [
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 23),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((8, [(.int true), (.int true), (.unit false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int true), (.unit false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((20, [(.int true), (.int true), (.unit false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((10, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((21, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((11, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((13, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((18, [(.int true), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((19, [(.int true), (.int true), (.unit false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_1_0 : List Row8 := [
    (((24, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((25, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0),
  (table_3_0)]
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
  · rfl
  rfl
end Core0.OgClosureLoop

namespace Core0.OgClosureLoopBad.Emitted
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.openRegion (.iter 5 5) 6),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Owner (0, [])))])), (.takeLiteral (.int (5)))]) (.test 7 14)),
    (.openRegion .block 8),
    (.openRegion .block 9),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 10)),
    (.fallTo 11),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.fallTo 13),
    (.continueLoop),
    (.fallTo 15),
    (.perform (.last 2) 16),
    (.perform (.last 2) 17),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((6, [(.int true), (.unit false)]), [((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((7, [(.int true), (.unit false)]), [((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((14, [(.int true), (.unit false)]), [((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((8, [(.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((15, [(.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((9, [(.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((16, [(.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((17, [(.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_1_0 : List Row8 := [
    (((18, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((20, [(.int true), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((21, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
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
end Core0.OgClosureLoopBad.Emitted

namespace Core0.OgComputedIndex
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 6 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3)))]) (.ignore 7)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeLiteral (.int (4)))]) (.ignore 8)),
    (.declare 1 9),
    (.eval (.call 1 []) (.store (.Owner (1, [])) 10)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeExpr (.call 1 []))]) (.ignore 11)),
    (.declare 2 12),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 13)),
    (.declare 3 14),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 15)),
    (.declare 4 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 17)),
    (.declare 7 18),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (7, [])) 19)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 20),
    (.eval (.atom (.move (7, []))) (.store (.Owner (0, [])) 21)),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 22))]

def code_22 : List Node := [
    (.perform (.watch 5 (1, []) []) 23),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 24),
    (.perform (.touch 5) 25),
    (.perform (.last 5) 26),
    (.perform (.last 5) 27),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((6, [(.int true), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((7, [(.int true), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((8, [(.int true), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((10, [(.int true), (.int true), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((11, [(.int true), (.int true), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((12, [(.int true), (.int true), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((13, [(.int true), (.int true), (.int true), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((14, [(.int true), (.int true), (.int true), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((15, [(.int true), (.int true), (.int true), (.int true), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.int true), (.int true), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((17, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((18, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((19, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((20, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((22, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((24, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), []))]

def table_0_24 : List Row8 := [
    (((25, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((26, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), [])),
    (((27, [(.int true), (.int true), (.int true), (.int true), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((30, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
  (table_1_0),
  (table_2_0),
  (table_3_0)]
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
  · rfl
  rfl
end Core0.OgComputedIndex
