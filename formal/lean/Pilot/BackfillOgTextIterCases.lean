import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgTextIter
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 1 [.Snd]),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 10)),
    (.borrow .Shared (.Via 0 []) 11),
    (.openRegion (.iter 11 11) 12),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 13 22)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 14)),
    (.openRegion .block 15),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.takeLiteral (.int (0)))]) (.test 16 19)),
    (.openRegion .block 17),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 3 [(.lend (.Owner (2, [])))]))]) (.store (.Owner (1, [])) 18)),
    (.fallTo 19),
    (.fallTo 20),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 21)),
    (.continueLoop)]

def code_22 : List Node := [
    (.fallTo 23),
    (.endChild 24),
    (.fallTo 25),
    (.declare 4 26),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 27)),
    (.borrow .Shared (.Via 0 []) 28),
    (.openRegion (.iter 28 28) 29),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 30 35)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.store (.Owner (4, [])) 31)),
    (.openRegion .block 32),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 3 [(.lend (.Owner (4, [])))]))]) (.store (.Owner (1, [])) 33)),
    (.fallTo 34),
    (.continueLoop),
    (.fallTo 36),
    (.endChild 37),
    (.fallTo 38),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 40),
    (.declare 0 41),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 42)),
    (.declare 1 43),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 44))]

def code_44 : List Node := [
    (.perform (.watch 6 (0, []) []) 45),
    (.declare 2 46),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 47)),
    (.openRegion (.iter 47 47) 48),
    (.perform (.touch 6) 49),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 50 58)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 51)),
    (.openRegion .block 52),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.takeLiteral (.int (0)))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 55)),
    (.fallTo 56),
    (.fallTo 57),
    (.continueLoop),
    (.perform (.last 6) 59),
    (.fallTo 60),
    (.declare 3 61),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (3, [])) 62)),
    (.declare 4 63),
    (.eval (.atom (.lit (.record (.int (3)) (.int (4))))) (.store (.Owner (4, [])) 64)),
    (.perform (.watch 7 (0, []) []) 65),
    (.declare 5 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 67)),
    (.openRegion (.iter 67 67) 68),
    (.perform (.touch 7) 69),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 70 78)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 71)),
    (.openRegion .block 72),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.bindView 73)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 74),
    (.endChild 75),
    (.fallTo 76),
    (.fallTo 77),
    (.continueLoop),
    (.perform (.last 7) 79),
    (.fallTo 80),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 81)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 82),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((16, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((27, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((30, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((35, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((31, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((36, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((32, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((37, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((38, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((34, [(.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((39, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((40, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((41, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((46, [(.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), []))]

def table_2_8 : List Row8 := [
    (((47, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((48, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((49, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((50, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((58, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((51, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((59, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), []))]

def table_2_16 : List Row8 := [
    (((60, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((56, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((61, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((57, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])),
    (((62, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (0, []))))], [(6, [])]), []))]

def table_2_24 : List Row8 := [
    (((63, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((66, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((67, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((68, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((69, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((70, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), []))]

def table_2_32 : List Row8 := [
    (((78, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((71, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((79, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((72, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((80, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((73, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (3, [.Fst])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((73, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (3, [.Snd])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((73, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (4, [.Fst])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), []))]

def table_2_40 : List Row8 := [
    (((73, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (4, [.Snd])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((81, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((74, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (3, [.Fst])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((74, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (3, [.Snd])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((74, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (4, [.Fst])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((74, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lChild .Shared (.loc (4, [.Snd])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((82, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((75, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [(.lHidden, []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), []))]

def table_2_48 : List Row8 := [
    (((76, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])),
    (((77, [(.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (0, []))))], [(7, [])]), []))]

def table_3_0 : List Row8 := [
    (((83, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((84, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((85, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.record (.int ()) (.int ())))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 83), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 84), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 85)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32 ++ table_2_40 ++ table_2_48),
  (table_3_0),
  (table_4_0),
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 5 = true := by rfl
theorem frame_1_30 : segment (rows evidence 1) (check g own ph evidence 1) 30 5 = true := by rfl
theorem frame_1_35 : segment (rows evidence 1) (check g own ph evidence 1) 35 1 = true := by rfl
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
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 5 = true := by rfl
theorem frame_2_40 : segment (rows evidence 2) (check g own ph evidence 2) 40 5 = true := by rfl
theorem frame_2_45 : segment (rows evidence 2) (check g own ph evidence 2) 45 5 = true := by rfl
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
    OgRows.advance frame_2_45 (by rfl))))))))))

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
  rfl

theorem function_4 :
    (((List.zip g.functions evidence).drop 4).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_5 :
    (((List.zip g.functions evidence).drop 5).take 1).all (OgRows.valid g ifc own ph) = true := by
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
    by rfl))))))
end Core0.OgTextIter

namespace Core0.OgTextIterBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.declare 1 6),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 7)),
    (.openRegion (.iter 7 7) 8),
    (.perform (.touch 2) 9),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 10 20)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 11)),
    (.openRegion .block 12),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0)))]) (.test 13 18)),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.atom (.lit (.int (120)))) (.store (.Owner (2, [])) 16)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 17)),
    (.fallTo 18),
    (.fallTo 19),
    (.continueLoop),
    (.perform (.last 2) 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 23),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((6, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((7, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.int true), (.int false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int true), (.int false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((10, [(.int true), (.int true), (.int false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((20, [(.int true), (.int true), (.int false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((11, [(.int true), (.int true), (.int false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((21, [(.int true), (.int true), (.int false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((22, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_16 : List Row8 := [
    (((18, [(.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((23, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((19, [(.int true), (.int true), (.int false)]), [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((15, [(.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((16, [(.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_1_0 : List Row8 := [
    (((24, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((25, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((26, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgTextIterBad

namespace Core0.OgUnusedBinding
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (0)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))]) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 0 11),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 12)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 13)),
    (.declare 1 14),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (1, [])) 15)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 16)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Snd])) 17)),
    (.eval (.call 9 [(.lend (.Owner (1, [])))]) (.test 18 46)),
    (.openRegion .block 19),
    (.perform (.watch 5 (1, [.Snd, .Snd]) [.Fst]) 20),
    (.perform (.watch 6 (1, [.Snd, .Snd]) [.Snd]) 21),
    (.eval (.call 0 [(.lend (.Owner (1, [.Snd, .Snd])))]) (.test 22 43))]

def code_22 : List Node := [
    (.perform (.last 5) 23),
    (.perform (.last 6) 24),
    (.openRegion .block 25),
    (.declare 3 26),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 27)),
    (.eval (.call 9 [(.lend (.Owner (3, [])))]) (.test 28 37)),
    (.openRegion .block 29),
    (.perform (.watch 7 (3, [.Snd, .Snd]) [.Fst]) 30),
    (.perform (.watch 8 (3, [.Snd, .Snd]) [.Snd]) 31),
    (.perform (.touch 7) 32),
    (.perform (.last 7) 33),
    (.perform (.last 8) 34),
    (.perform (.last 7) 35),
    (.perform (.last 8) 36),
    (.fallTo 37),
    (.perform (.last 7) 38),
    (.perform (.last 8) 39),
    (.fallTo 40),
    (.perform (.last 5) 41),
    (.perform (.last 6) 42),
    (.fallTo 46),
    (.perform (.last 5) 44)]

def code_44 : List Node := [
    (.perform (.last 6) 45),
    (.fallTo 46),
    (.perform (.last 5) 47),
    (.perform (.last 6) 48),
    (.perform (.last 7) 49),
    (.perform (.last 8) 50),
    (.perform (.last 5) 51),
    (.perform (.last 6) 52),
    (.perform (.last 7) 53),
    (.perform (.last 8) 54),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 56),
    (.declare 0 57),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (0, [])) 58)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd, .Fst, .Fst])) 59)),
    (.eval (.call 7 []) (.store (.Owner (0, [.Snd, .Fst, .Snd])) 60)),
    (.eval (.call 10 [(.lend (.Owner (0, [])))]) (.test 61 76)),
    (.openRegion .block 62),
    (.perform (.watch 5 (0, [.Snd, .Fst]) [.Fst]) 63),
    (.perform (.watch 6 (0, [.Snd, .Fst]) [.Snd]) 64),
    (.perform (.last 5) 65),
    (.perform (.last 6) 66)]

def code_66 : List Node := [
    (.declare 5 67),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.int (0)) (.int (0))) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (5, [])) 68)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (5, [.Snd, .Snd, .Fst, .Fst])) 69)),
    (.eval (.call 7 []) (.store (.Owner (5, [.Snd, .Snd, .Fst, .Snd])) 70)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (5, [.Snd, .Snd, .Snd, .Fst])) 71)),
    (.eval (.call 7 []) (.store (.Owner (5, [.Snd, .Snd, .Snd, .Snd])) 72)),
    (.eval (.atom (.move (5, []))) (.store (.Owner (0, [])) 73)),
    (.perform (.last 5) 74),
    (.perform (.last 6) 75),
    (.fallTo 91),
    (.openRegion .block 77),
    (.perform (.watch 7 (0, [.Snd, .Snd, .Fst]) [.Fst]) 78),
    (.perform (.watch 8 (0, [.Snd, .Snd, .Fst]) [.Snd]) 79),
    (.perform (.watch 9 (0, [.Snd, .Snd, .Snd]) [.Fst]) 80),
    (.perform (.watch 10 (0, [.Snd, .Snd, .Snd]) [.Snd]) 81),
    (.perform (.last 9) 82),
    (.perform (.last 10) 83),
    (.perform (.touch 7) 84),
    (.perform (.last 7) 85),
    (.perform (.last 8) 86),
    (.perform (.last 7) 87),
    (.perform (.last 8) 88)]

def code_88 : List Node := [
    (.perform (.last 9) 89),
    (.perform (.last 10) 90),
    (.fallTo 91),
    (.perform (.last 7) 92),
    (.perform (.last 8) 93),
    (.eval (.call 10 [(.lend (.Owner (0, [])))]) (.test 94 107)),
    (.openRegion .block 95),
    (.perform (.watch 11 (0, [.Snd, .Snd, .Fst]) [.Fst]) 96),
    (.perform (.watch 12 (0, [.Snd, .Snd, .Fst]) [.Snd]) 97),
    (.perform (.last 11) 98),
    (.perform (.last 12) 99),
    (.declare 6 100),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.int (0)))))))) (.store (.Owner (6, [])) 101)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (6, [.Snd, .Fst, .Fst])) 102)),
    (.eval (.call 7 []) (.store (.Owner (6, [.Snd, .Fst, .Snd])) 103)),
    (.eval (.atom (.move (6, []))) (.store (.Owner (0, [])) 104)),
    (.perform (.last 11) 105),
    (.perform (.last 12) 106),
    (.fallTo 107),
    (.perform (.last 5) 108),
    (.perform (.last 6) 109),
    (.perform (.last 7) 110)]

def code_110 : List Node := [
    (.perform (.last 8) 111),
    (.perform (.last 9) 112),
    (.perform (.last 10) 113),
    (.perform (.last 11) 114),
    (.perform (.last 12) 115),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 117),
    (.eval (.call 2 []) (.ignore 118)),
    (.eval (.call 3 []) (.ignore 119)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), [])),
    (((6, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((9, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), []), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((17, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(5, (.loan (.loc (1, [.Snd, .Snd]))))], [(5, [.Fst])]), [])),
    (((48, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(5, (.loan (.loc (1, [.Snd, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), []))]

def table_2_16 : List Row8 := [
    (((49, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(5, (.loan (.loc (1, [.Snd, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), [])),
    (((43, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(5, (.loan (.loc (1, [.Snd, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), [])),
    (((50, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd])]), [])),
    (((44, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd])]), [])),
    (((51, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((45, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_32 : List Row8 := [
    (((37, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (3, [.Snd, .Snd]))))], [(7, [.Fst])]), [])),
    (((39, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (3, [.Snd, .Snd])))), (8, (.loan (.loc (3, [.Snd, .Snd]))))], [(8, [.Snd]), (7, [.Fst])]), [])),
    (((40, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (3, [.Snd, .Snd])))), (8, (.loan (.loc (3, [.Snd, .Snd]))))], [(8, [.Snd]), (7, [.Fst])]), []))]

def table_2_40 : List Row8 := [
    (((41, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(8, (.loan (.loc (3, [.Snd, .Snd]))))], [(8, [.Snd])]), [])),
    (((42, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((55, [(.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), []), (([], []), [])),
    (((56, [(.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((57, [(.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((58, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((59, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((60, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((61, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((76, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((62, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((77, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((63, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(5, (.loan (.loc (0, [.Snd, .Fst]))))], [(5, [.Fst])]), [])),
    (((78, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(7, [.Fst])]), [])),
    (((64, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(5, (.loan (.loc (0, [.Snd, .Fst])))), (6, (.loan (.loc (0, [.Snd, .Fst]))))], [(6, [.Snd]), (5, [.Fst])]), [])),
    (((79, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd]), (7, [.Fst])]), [])),
    (((65, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(6, (.loan (.loc (0, [.Snd, .Fst]))))], [(6, [.Snd])]), [])),
    (((80, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(9, [.Fst]), (8, [.Snd]), (7, [.Fst])]), []))]

def table_3_16 : List Row8 := [
    (((66, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((81, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Snd])))), (10, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(10, [.Snd]), (9, [.Fst]), (8, [.Snd]), (7, [.Fst])]), [])),
    (((67, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((82, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (10, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(10, [.Snd]), (8, [.Snd]), (7, [.Fst])]), [])),
    (((68, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((83, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd]), (7, [.Fst])]), [])),
    (((69, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((84, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd]), (7, [.Fst])]), []))]

def table_3_24 : List Row8 := [
    (((70, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((85, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd])]), [])),
    (((71, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((86, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((72, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((87, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((73, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((88, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_32 : List Row8 := [
    (((74, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((89, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((75, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((90, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((91, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((92, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((93, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((94, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_40 : List Row8 := [
    (((107, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((95, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((108, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((96, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(11, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(11, [.Fst])]), [])),
    (((109, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((97, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(11, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (12, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(12, [.Snd]), (11, [.Fst])]), [])),
    (((110, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((98, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(12, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(12, [.Snd])]), []))]

def table_3_48 : List Row8 := [
    (((111, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((99, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((112, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((100, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((113, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((101, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((114, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((102, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_56 : List Row8 := [
    (((115, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((103, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((104, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((105, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((106, [(.record (.int true) (.record (.record (.int true) (.int true)) (.record (.record (.int true) (.int true)) (.record (.int true) (.int true))))), (.unit false), (.unit false), (.unit false), (.unit false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false))))), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((116, []), []), (([], []), [])),
    (((117, []), [((.lOpen .block), [])]), (([], []), [])),
    (((118, []), [((.lOpen .block), [])]), (([], []), [])),
    (((119, []), [((.lOpen .block), [])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((120, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((121, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true))))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((122, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((123, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((124, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((125, [(.record (.int false) (.record (.record (.int false) (.int false)) (.record (.record (.int false) (.int false)) (.record (.int false) (.int false)))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ()))))) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))), (.unit ()), (.unit ()), (.unit ()), (.unit ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ())))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 116), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 120), ((.mk [(.byMut, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ()))))), (.byTake, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ()))))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 121), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 122), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 123), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 124), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.int ()))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 125)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88 ++ code_110)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32 ++ table_2_40),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24 ++ table_3_32 ++ table_3_40 ++ table_3_48 ++ table_3_56),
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
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 5 = true := by rfl
theorem frame_2_40 : segment (rows evidence 2) (check g own ph evidence 2) 40 5 = true := by rfl
theorem frame_2_45 : segment (rows evidence 2) (check g own ph evidence 2) 45 1 = true := by rfl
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
    OgRows.advance frame_2_45 (by rfl))))))))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 5 = true := by rfl
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 5 = true := by rfl
theorem frame_3_30 : segment (rows evidence 3) (check g own ph evidence 3) 30 5 = true := by rfl
theorem frame_3_35 : segment (rows evidence 3) (check g own ph evidence 3) 35 5 = true := by rfl
theorem frame_3_40 : segment (rows evidence 3) (check g own ph evidence 3) 40 5 = true := by rfl
theorem frame_3_45 : segment (rows evidence 3) (check g own ph evidence 3) 45 5 = true := by rfl
theorem frame_3_50 : segment (rows evidence 3) (check g own ph evidence 3) 50 5 = true := by rfl
theorem frame_3_55 : segment (rows evidence 3) (check g own ph evidence 3) 55 5 = true := by rfl
theorem frame_3_60 : segment (rows evidence 3) (check g own ph evidence 3) 60 1 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (
    OgRows.advance frame_3_25 (
    OgRows.advance frame_3_30 (
    OgRows.advance frame_3_35 (
    OgRows.advance frame_3_40 (
    OgRows.advance frame_3_45 (
    OgRows.advance frame_3_50 (
    OgRows.advance frame_3_55 (
    OgRows.advance frame_3_60 (by rfl)))))))))))))

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_1 :
    (((List.zip g.functions evidence).drop 1).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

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
    by rfl)))))))))))
end Core0.OgUnusedBinding

namespace Core0.OgUnusedBindingBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (0)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 8)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 9)),
    (.declare 1 10),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 12)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Snd])) 13)),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.test 14 30)),
    (.openRegion .block 15),
    (.perform (.watch 3 (1, [.Snd, .Snd]) [.Fst]) 16),
    (.perform (.watch 4 (1, [.Snd, .Snd]) [.Snd]) 17),
    (.eval (.call 0 [(.lend (.Owner (1, [.Snd, .Snd])))]) (.test 18 27)),
    (.openRegion .block 19),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (1, [])) 20)),
    (.perform (.touch 3) 21),
    (.perform (.last 3) 22)]

def code_22 : List Node := [
    (.perform (.last 4) 23),
    (.fallTo 24),
    (.perform (.last 3) 25),
    (.perform (.last 4) 26),
    (.fallTo 30),
    (.perform (.last 3) 28),
    (.perform (.last 4) 29),
    (.fallTo 30),
    (.perform (.last 3) 31),
    (.perform (.last 4) 32),
    (.perform (.last 3) 33),
    (.perform (.last 4) 34),
    (.eval (.atom (.lit (.unit ()))) .give),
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
    (((5, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), []), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((13, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, [.Snd, .Snd]))))], [(3, [.Fst])]), [])),
    (((32, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), []))]

def table_1_16 : List Row8 := [
    (((33, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), [])),
    (((27, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), [])),
    (((34, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), [])),
    (((28, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd])]), [])),
    (((29, [(.int false), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((35, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((36, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((37, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((38, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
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
end Core0.OgUnusedBindingBad
