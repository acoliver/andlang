import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgElementMatch
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 8 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (8, [])) 4)),
    (.declare 4 5),
    (.eval (.call 4 []) (.store (.Owner (4, [])) 6)),
    (.declare 6 7),
    (.eval (.atom (.copyInt (.Via 2 []))) (.store (.Owner (6, [])) 8)),
    (.declare 9 9),
    (.eval (.atom (.copyInt (.Via 3 []))) (.store (.Owner (9, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 10 [(.lend (.Owner (6, []))), (.lend (.Owner (9, [])))]) (.test 12 28)),
    (.openRegion .block 13),
    (.declare 10 14),
    (.eval (.call 5 [(.lend (.Owner (8, [])))]) (.store (.Owner (10, [])) 15)),
    (.eval (.call 6 [(.lend (.Owner (10, [])))]) (.test 16 25)),
    (.openRegion .block 17),
    (.declare 7 18),
    (.eval (.call 7 [(.lend (.Owner (10, [.Snd, .Fst])))]) (.store (.Owner (7, [])) 19)),
    (.declare 11 20),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (11, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (7, [.Fst])))) (.store (.Owner (11, [.Fst])) 22))]

def code_22 : List Node := [
    (.eval (.atom (.copyInt (.Owner (7, [.Snd])))) (.store (.Owner (11, [.Snd])) 23)),
    (.eval (.call 8 [(.lend (.Owner (4, []))), (.takeMove (11, []))]) (.ignore 24)),
    (.fallTo 25),
    (.fallTo 26),
    (.eval (.call 9 [(.lend (.Owner (6, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (6, [])) 27)),
    (.continueLoop),
    (.fallTo 29),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 31),
    (.declare 1 32),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 33)),
    (.declare 2 34),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 35)),
    (.declare 3 36),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 37)),
    (.openRegion (.iter 37 37) 38),
    (.eval (.call 9 [(.lend (.Owner (3, []))), (.takeExpr (.call 11 [(.lend (.Owner (1, [])))]))]) (.test 39 61)),
    (.openRegion .block 40),
    (.declare 7 41),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 42)),
    (.eval (.call 6 [(.lend (.Owner (7, [])))]) (.test 43 48)),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.declare 4 45),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd, .Snd, .Fst])))) (.store (.Owner (4, [])) 46)),
    (.eval (.call 10 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (2, [])) 47)),
    (.fallTo 58),
    (.eval (.call 6 [(.lend (.Owner (7, [])))]) (.test 49 56)),
    (.openRegion .block 50),
    (.declare 5 51),
    (.eval (.call 7 [(.lend (.Owner (7, [.Snd, .Snd, .Snd, .Fst])))]) (.store (.Owner (5, [])) 52)),
    (.declare 6 53),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (6, [])) 54)),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 9 [(.lend (.Owner (6, []))), (.takeExpr (.call 11 [(.lend (.Owner (5, [.Fst])))]))]))]) (.store (.Owner (2, [])) 55)),
    (.fallTo 58),
    (.openRegion .block 57),
    (.fallTo 58),
    (.eval (.call 9 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 59)),
    (.fallTo 60),
    (.continueLoop),
    (.fallTo 62),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 64),
    (.declare 1 65),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 66))]

def code_66 : List Node := [
    (.eval (.call 12 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (2)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.record (.record (.int (3)) (.int (0))) (.int (1)))))))]) (.ignore 67)),
    (.declare 2 68),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 69)),
    (.declare 3 70),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 71)),
    (.eval (.call 13 [(.takeExpr (.call 11 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1)))]) (.test 72 86)),
    (.declare 6 73),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 74)),
    (.eval (.call 6 [(.lend (.Owner (6, [])))]) (.test 75 86)),
    (.openRegion .block 76),
    (.declare 4 77),
    (.eval (.call 7 [(.lend (.Owner (6, [.Snd, .Snd, .Snd, .Fst])))]) (.store (.Owner (4, [])) 78)),
    (.declare 5 79),
    (.eval (.atom (.copyInt (.Owner (6, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (5, [])) 80)),
    (.eval (.call 9 [(.lend (.Owner (5, []))), (.takeLiteral (.int (0)))]) (.test 81 85)),
    (.openRegion .block 82),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 11 [(.lend (.Owner (4, [.Fst])))]))]) (.store (.Owner (2, [])) 83)),
    (.fallTo 84),
    (.fallTo 86),
    (.fallTo 86),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 88)]

def code_88 : List Node := [
    (.declare 0 89),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 90)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (0)) (.record (.record (.int (1)) (.int (0))) (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.int (0)))))))]) (.ignore 91)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1)) (.record (.record (.int (0)) (.int (0))) (.record (.int (4)) (.record (.record (.int (0)) (.int (0))) (.int (0)))))))]) (.ignore 92)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (2)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.record (.record (.int (2)) (.int (0))) (.int (5)))))))]) (.ignore 93)),
    (.declare 1 94),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 95)),
    (.eval (.call 12 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1)) (.record (.record (.int (0)) (.int (0))) (.record (.int (4)) (.record (.record (.int (0)) (.int (0))) (.int (0)))))))]) (.ignore 96)),
    (.eval (.call 12 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (2)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.record (.record (.int (2)) (.int (0))) (.int (5)))))))]) (.ignore 97)),
    (.declare 2 98),
    (.eval (.call 13 [(.takeExpr (.call 1 [(.takeMove (1, []))])), (.takeExpr (.call 2 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (2, [])) 99)),
    (.declare 3 100),
    (.eval (.call 4 []) (.store (.Owner (3, [])) 101)),
    (.declare 5 102),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 103)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (5, [])) 104)),
    (.eval (.call 14 [(.lend (.Owner (3, []))), (.takeMove (5, []))]) (.ignore 105)),
    (.declare 4 106),
    (.declare 6 107),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 108)),
    (.declare 7 109),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (7, [])) 110))]

def code_110 : List Node := [
    (.declare 8 111),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (8, [])) 112)),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (6, []))), (.lend (.Owner (7, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (4, [])) 113)),
    (.eval (.call 11 [(.lend (.Owner (4, [])))]) (.ignore 114)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 115),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.int (0)))))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.int false), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((15, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))))), (.record (.int false) (.int false))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((20, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false), (.int false), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true))))), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((30, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), []), (([], []), [])),
    (((31, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((32, [(.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((34, [(.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((35, [(.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((36, [(.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((37, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((38, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((39, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((61, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((40, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), []), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((62, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((41, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((42, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((43, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((48, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((44, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((49, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((56, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((45, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((50, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((57, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((46, [(.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((51, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((58, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((47, [(.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((52, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((59, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((53, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((60, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((54, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((55, [(.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((63, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), []), (([], []), [])),
    (((64, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((65, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((66, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((67, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((68, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((69, [(.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((70, [(.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((71, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((72, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((86, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((73, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((74, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((75, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((86, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((76, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((77, [(.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((78, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((79, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((80, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((81, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((85, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((82, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((83, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((84, [(.int false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((87, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((88, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((89, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((90, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((91, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((92, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((93, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((94, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((95, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((96, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((97, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((98, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((99, [(.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((100, [(.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((101, [(.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((102, [(.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((103, [(.int true), (.int false), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((104, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((105, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((106, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((107, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((108, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((109, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((110, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((111, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((112, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((113, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((114, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((115, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((116, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((117, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((118, [(.record (.int false) (.record (.record (.int false) (.int false)) (.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((119, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((120, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((121, [(.int false), (.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((122, [(.int false), (.int false)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((123, [(.int false)]), []), (([], []), []))]

def table_12_0 : List Row8 := [
    (((124, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))))]), []), (([], []), []))]

def table_13_0 : List Row8 := [
    (((125, [(.int true), (.int true)]), []), (([], []), []))]

def table_14_0 : List Row8 := [
    (((126, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))))), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ())))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ())))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 87), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 116), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ())))))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 117), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 118), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 119), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 120), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 121), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 122), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 123), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 124), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 125), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 126)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88 ++ code_110)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0),
  (table_10_0),
  (table_11_0),
  (table_12_0),
  (table_13_0),
  (table_14_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 5 = true := by rfl
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 4 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (
    OgRows.advance frame_0_25 (by rfl))))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 5 = true := by rfl
theorem frame_1_30 : segment (rows evidence 1) (check g own ph evidence 1) 30 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (
    OgRows.advance frame_1_30 (by rfl)))))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (by rfl)))))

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

theorem function_10 :
    (((List.zip g.functions evidence).drop 10).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_11 :
    (((List.zip g.functions evidence).drop 11).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_12 :
    (((List.zip g.functions evidence).drop 12).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_13 :
    (((List.zip g.functions evidence).drop 13).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_14 :
    (((List.zip g.functions evidence).drop 14).take 1).all (OgRows.valid g ifc own ph) = true := by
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
    nextFrame function_13 (
    nextFrame function_14 (
    by rfl)))))))))))))))
end Core0.OgElementMatch

namespace Core0.OgElementMatchBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 4)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (0)) (.record (.record (.int (1)) (.int (0))) (.int (0)))))]) (.ignore 5)),
    (.declare 2 6),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 7)),
    (.declare 4 8),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 9)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 10 16)),
    (.openRegion .block 11),
    (.declare 3 12),
    (.eval (.call 6 [(.lend (.Owner (4, [.Snd, .Fst])))]) (.store (.Owner (3, [])) 13)),
    (.declare 5 14),
    (.eval (.call 8 [(.lend (.Owner (3, [.Fst]))), (.takeExpr (.call 7 [(.lend (.Owner (2, [])))]))]) (.store (.Owner (5, [])) 15)),
    (.eval (.atom (.move (5, []))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 18),
    (.declare 0 19),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 20)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((17, [(.int false)]), []), (([], []), [])),
    (((18, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, [(.int false), (.record (.int true) (.record (.record (.int true) (.int true)) (.int true)))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((25, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((26, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((27, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((28, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28)]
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
  (table_6_0),
  (table_7_0),
  (table_8_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgElementMatchBad

namespace Core0.OgElementRead
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 6)),
    (.declare 2 7),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (0)))]) (.test 10 19)),
    (.openRegion .block 11),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 12)),
    (.declare 4 13),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 14)),
    (.eval (.atom (.copyInt (.Owner (3, [.Fst])))) (.store (.Owner (4, [.Fst])) 15)),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd])))) (.store (.Owner (4, [.Snd])) 16)),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 17)),
    (.fallTo 18),
    (.continueLoop),
    (.fallTo 20),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 3 23),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 24)),
    (.declare 4 25),
    (.eval (.call 4 [(.lend (.Owner (3, [.Snd])))]) (.store (.Owner (4, [])) 26)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 28),
    (.declare 0 29),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 30)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1)) (.int (2))))]) (.ignore 31)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (3)) (.int (4))))]) (.ignore 32)),
    (.declare 1 33),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 34)),
    (.declare 2 35),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 36)),
    (.declare 9 37),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (9, [])) 38)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (9, [.Fst])) 39)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (9, [.Snd])) 40)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeMove (9, []))]) (.ignore 41)),
    (.declare 3 42),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 43)),
    (.declare 4 44)]

def code_44 : List Node := [
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 45)),
    (.declare 5 46),
    (.eval (.call 3 []) (.store (.Owner (5, [])) 47)),
    (.declare 10 48),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (1)) (.record (.unit ()) (.int (0))))))) (.store (.Owner (10, [])) 49)),
    (.eval (.call 3 []) (.store (.Owner (10, [.Fst])) 50)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (10, [.Snd, .Snd, .Snd])) 51)),
    (.eval (.call 8 [(.lend (.Owner (5, []))), (.takeMove (10, []))]) (.ignore 52)),
    (.declare 6 53),
    (.eval (.call 3 []) (.store (.Owner (6, [])) 54)),
    (.declare 11 55),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (11, [])) 56)),
    (.eval (.call 3 []) (.store (.Owner (11, [.Fst])) 57)),
    (.eval (.atom (.move (5, []))) (.store (.Owner (11, [.Snd])) 58)),
    (.eval (.call 6 [(.lend (.Owner (6, []))), (.takeMove (11, []))]) (.ignore 59)),
    (.declare 7 60),
    (.declare 12 61),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (12, [])) 62)),
    (.declare 13 63),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (13, [])) 64)),
    (.eval (.call 1 [(.lend (.Owner (6, []))), (.lend (.Owner (12, []))), (.lend (.Owner (13, [])))]) (.store (.Owner (7, [])) 65)),
    (.declare 8 66)]

def code_66 : List Node := [
    (.eval (.call 4 [(.lend (.Owner (6, [])))]) (.store (.Owner (8, [])) 67)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 68),
    (.perform (.inspect (.copyInt (.Owner (7, [])))) 69),
    (.perform (.inspect (.copyInt (.Owner (8, [])))) 70),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((15, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((21, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((27, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((28, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((35, [(.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((43, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((51, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_32 : List Row8 := [
    (((59, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_40 : List Row8 := [
    (((67, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((69, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((70, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((71, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((72, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((73, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((74, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((75, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((76, [(.int false), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.record (.int ()) (.record (.unit ()) (.int ())))), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.int ()) (.record (.unit ()) (.int ())))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32 ++ table_2_40),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 5 = true := by rfl
theorem frame_2_40 : segment (rows evidence 2) (check g own ph evidence 2) 40 4 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (
    OgRows.advance frame_2_25 (
    OgRows.advance frame_2_30 (
    OgRows.advance frame_2_35 (
    OgRows.advance frame_2_40 (by rfl)))))))))

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)

theorem function_1 :
    (((List.zip g.functions evidence).drop 1).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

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
end Core0.OgElementRead

namespace Core0.OgElementReadBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 4)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1)) (.int (2))))]) (.ignore 5)),
    (.declare 2 6),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 7)),
    (.declare 3 8),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 9)),
    (.declare 4 10),
    (.eval (.call 8 [(.lend (.Owner (3, [.Fst]))), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (2, [])))]))]))]) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 13),
    (.declare 1 14),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 15)),
    (.declare 4 16),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (1)) (.record (.unit ()) (.int (0))))))) (.store (.Owner (4, [])) 17)),
    (.eval (.call 3 []) (.store (.Owner (4, [.Fst])) 18)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [.Snd, .Snd, .Snd])) 19)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 20)),
    (.declare 2 21),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 22))]

def code_22 : List Node := [
    (.declare 3 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 24)),
    (.declare 5 25),
    (.declare 6 26),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (6, [])) 27)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.test 28 31)),
    (.openRegion .block 29),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.store (.Owner (6, [])) 30)),
    (.fallTo 31),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (5, [])) 32)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 34),
    (.declare 0 35),
    (.declare 2 36),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 37)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.store (.Owner (0, [])) 38)),
    (.declare 1 39),
    (.declare 3 40),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 41)),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 42)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 43),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 44)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((12, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), []), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.int false), (.int false), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((20, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.unit false) (.int false)))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((33, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((34, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((41, [(.int true), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((45, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((46, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((47, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((48, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((49, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((50, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((51, [(.int false), (.record (.int true) (.record (.int true) (.record (.unit true) (.int true))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.record (.unit ()) (.int ())))), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.record (.int ()) (.record (.unit ()) (.int ())))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 51)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgElementReadBad

namespace Core0.OgElementStore
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.move (3, []))) (.store (.Owner (4, [])) 4)),
    (.perform (.inspect (.copyInt (.Via 0 [.Fst]))) 5),
    (.eval (.call 2 [(.takeMove (4, []))]) (.store (.Via 0 [.Fst]) 6)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.declare 4 11),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 12)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [.Fst])) 13)),
    (.eval (.call 3 []) (.store (.Owner (4, [.Snd])) 14)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 15)),
    (.declare 1 16),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 17)),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeMove (0, []))]) (.ignore 18)),
    (.declare 2 19),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 20)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [.Snd])) 21)),
    (.declare 3 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (7)))) (.store (.Owner (3, [.Fst])) 23)),
    (.eval (.call 3 []) (.store (.Owner (3, [.Snd])) 24)),
    (.declare 5 25),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 26)),
    (.declare 6 27),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 28)),
    (.eval (.call 0 [(.lend (.Owner (2, []))), (.lend (.Owner (5, []))), (.lend (.Owner (6, []))), (.takeMove (3, []))]) (.ignore 29)),
    (.perform (.inspect (.copyInt (.Owner (2, [.Fst])))) 30),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((15, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.record (.int true) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((23, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((31, [(.record (.int true) (.int true))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((32, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((33, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((34, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  rfl
end Core0.OgElementStore
