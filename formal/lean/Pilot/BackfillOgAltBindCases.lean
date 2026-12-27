import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgAltBind
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.lend (.Via 0 [.Snd]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 8 11)),
    (.openRegion .block 9),
    (.eval (.call 5 [(.takeExpr (.call 0 [(.lend (.Via 0 [.Snd, .Fst, .Fst]))])), (.takeExpr (.call 4 [(.lend (.Via 0 [.Snd, .Fst, .Fst, .Fst]))]))]) (.store (.Owner (2, [])) 10)),
    (.fallTo 18),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 12 15)),
    (.openRegion .block 13),
    (.eval (.call 5 [(.takeExpr (.call 0 [(.lend (.Via 0 [.Snd, .Snd, .Fst, .Snd]))])), (.takeExpr (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Fst, .Snd, .Fst]))]))]) (.store (.Owner (2, [])) 14)),
    (.fallTo 18),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 17)),
    (.fallTo 18),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 23)),
    (.declare 1 24),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (0))))))) (.store (.Owner (1, [])) 25)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Fst])) 26)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Fst])) 27)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Snd])) 28)),
    (.declare 2 29),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 30)),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 31 33)),
    (.openRegion .block 32),
    (.fallTo 52),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 34 43)),
    (.openRegion .block 35),
    (.perform (.watch 4 (1, [.Snd, .Fst, .Fst]) [.Fst]) 36),
    (.perform (.watch 5 (1, [.Snd, .Fst, .Fst]) [.Snd]) 37),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Owner (1, [.Snd, .Fst, .Fst])))]))]) (.store (.Owner (2, [])) 38)),
    (.perform (.last 4) 39),
    (.perform (.last 5) 40),
    (.perform (.last 4) 41),
    (.perform (.last 5) 42),
    (.fallTo 52),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.perform (.watch 6 (1, [.Snd, .Snd, .Fst, .Snd]) [.Fst]) 45),
    (.perform (.watch 7 (1, [.Snd, .Snd, .Fst, .Snd]) [.Snd]) 46),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Owner (1, [.Snd, .Snd, .Fst, .Snd])))]))]) (.store (.Owner (2, [])) 47)),
    (.perform (.last 6) 48),
    (.perform (.last 7) 49),
    (.perform (.last 6) 50),
    (.perform (.last 7) 51),
    (.fallTo 52),
    (.perform (.last 6) 53),
    (.perform (.last 7) 54),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (1))))))) (.store (.Owner (1, [])) 55)),
    (.perform (.last 6) 56),
    (.perform (.last 7) 57),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 59),
    (.declare 0 60),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 61)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 62)),
    (.declare 1 63),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (0))))))) (.store (.Owner (1, [])) 64)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [.Snd, .Fst, .Fst, .Fst])) 65)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Fst, .Fst, .Snd])) 66))]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd, .Fst, .Snd])) 67)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.ignore 68)),
    (.eval (.call 2 []) (.ignore 69)),
    (.eval (.atom (.lit (.unit ()))) .give),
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
    (((5, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), []), (([], []), [])),
    (((6, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((10, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.int false), (.unit false)]), []), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((27, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((43, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(4, [.Fst])]), [])),
    (((45, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(6, [.Fst])]), [])),
    (((54, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((37, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst, .Fst])))), (5, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(5, [.Snd]), (4, [.Fst])]), [])),
    (((46, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd])))), (7, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(7, [.Snd]), (6, [.Fst])]), [])),
    (((55, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst, .Fst])))), (5, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(5, [.Snd]), (4, [.Fst])]), [])),
    (((47, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd])))), (7, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(7, [.Snd]), (6, [.Fst])]), [])),
    (((56, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(5, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(5, [.Snd])]), [])),
    (((48, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(7, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(7, [.Snd])]), []))]

def table_2_32 : List Row8 := [
    (((57, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.int true), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((58, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), []), (([], []), [])),
    (((59, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((60, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((66, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((69, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((70, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((71, [(.int true), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((72, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((73, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((74, [(.int false), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((75, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))] (.owned (.int ())) [(.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.int ())) [(.int ()), (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32),
  (table_3_0 ++ table_3_8),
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

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 4 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (
    OgRows.advance frame_2_25 (
    OgRows.advance frame_2_30 (
    OgRows.advance frame_2_35 (by rfl))))))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 2 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (by rfl)))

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
end Core0.OgAltBind

namespace Core0.OgAltBindBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 5)),
    (.declare 1 6),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (0))))))) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Fst])) 8)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Fst])) 9)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Snd])) 10)),
    (.declare 3 11),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.test 12 22)),
    (.openRegion .block 13),
    (.perform (.watch 3 (1, [.Snd, .Fst, .Fst]) [.Fst]) 14),
    (.perform (.watch 4 (1, [.Snd, .Fst, .Fst]) [.Snd]) 15),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (1))))))) (.store (.Owner (1, [])) 16)),
    (.eval (.call 4 [(.lend (.Owner (1, [.Snd, .Fst, .Fst, .Snd])))]) (.store (.Owner (3, [])) 17)),
    (.perform (.last 3) 18),
    (.perform (.last 4) 19),
    (.perform (.last 3) 20),
    (.perform (.last 4) 21),
    (.fallTo 36)]

def code_22 : List Node := [
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.test 23 33)),
    (.openRegion .block 24),
    (.perform (.watch 5 (1, [.Snd, .Snd, .Fst, .Snd]) [.Fst]) 25),
    (.perform (.watch 6 (1, [.Snd, .Snd, .Fst, .Snd]) [.Snd]) 26),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.record (.record (.int (0)) (.int (0))) (.int (0))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (1))))))) (.store (.Owner (1, [])) 27)),
    (.eval (.call 4 [(.lend (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Snd])))]) (.store (.Owner (3, [])) 28)),
    (.perform (.last 5) 29),
    (.perform (.last 6) 30),
    (.perform (.last 5) 31),
    (.perform (.last 6) 32),
    (.fallTo 36),
    (.openRegion .block 34),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 35)),
    (.fallTo 36),
    (.perform (.last 5) 37),
    (.perform (.last 6) 38),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 40),
    (.eval (.call 0 []) (.ignore 41)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((14, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(3, [.Fst])]), [])),
    (((24, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([(3, (.loan (.loc (1, [.Snd, .Fst, .Fst])))), (4, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(4, [.Snd]), (3, [.Fst])]), [])),
    (((25, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([(5, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(5, [.Fst])]), [])),
    (((35, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([(5, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), [])),
    (((36, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((37, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int false), (.record (.int true) (.record (.record (.record (.int true) (.int true)) (.int true)) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((39, []), []), (([], []), [])),
    (((40, []), [((.lOpen .block), [])]), (([], []), [])),
    (((41, []), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((42, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((43, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((44, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((45, [(.record (.int false) (.record (.record (.record (.int false) (.int false)) (.int false)) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.int ())) [(.int ()), (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.record (.int ()) (.int ())) (.int ())) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
  (table_1_0),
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
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgAltBindBad

namespace Core0.OgApartView
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 3 11)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 10)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 12),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (3, [])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeExpr (.call 8 [(.takeExpr (.call 7 [(.lend (.Via 1 []))]))]))]) (.store (.Via 0 []) 16)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 18),
    (.declare 7 19),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (7, [])) 20)),
    (.declare 3 21),
    (.eval (.call 0 [(.lend (.Via 2 []))]) (.store (.Owner (3, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 9 [(.lend (.Owner (3, [])))]) (.test 23 32)),
    (.openRegion .block 24),
    (.perform (.watch 7 (3, [.Snd, .Fst]) []) 25),
    (.declare 8 26),
    (.perform (.touch 7) 27),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (8, [])) 28)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (8, [])))]) (.ignore 29)),
    (.perform (.last 7) 30),
    (.perform (.last 7) 31),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (7, [])))]) (.ignore 34)),
    (.fallTo 35),
    (.perform (.last 7) 36),
    (.declare 9 37),
    (.eval (.call 0 [(.lend (.Via 2 []))]) (.store (.Owner (9, [])) 38)),
    (.eval (.call 9 [(.lend (.Owner (9, [])))]) (.test 39 48)),
    (.openRegion .block 40),
    (.perform (.watch 8 (9, [.Snd, .Fst]) []) 41),
    (.declare 10 42),
    (.perform (.touch 8) 43),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (10, [])) 44))]

def code_44 : List Node := [
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (10, [])))]) (.ignore 45)),
    (.perform (.last 8) 46),
    (.perform (.last 8) 47),
    (.fallTo 48),
    (.perform (.last 8) 49),
    (.eval (.call 9 [(.lend (.Via 1 []))]) (.test 50 56)),
    (.openRegion .block 51),
    (.declare 11 52),
    (.perform (.inspect (.copyInt (.Via 1 [.Snd, .Fst]))) 53),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (11, [])) 54)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (11, [])))]) (.ignore 55)),
    (.fallTo 58),
    (.openRegion .block 57),
    (.fallTo 58),
    (.perform (.last 7) 59),
    (.perform (.last 8) 60),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 62),
    (.declare 0 63),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 64)),
    (.declare 1 65),
    (.declare 2 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 67)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 68)),
    (.declare 3 69),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 70)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.ignore 71)),
    (.declare 4 72),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 73)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 74)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 75),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int true) (.record (.int true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((14, [(.int false), (.int false)]), []), (([], []), [])),
    (((15, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), []), (([], []), [])),
    (((18, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((32, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((24, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((25, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), [])),
    (((34, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), [])),
    (((35, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((27, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), [])),
    (((36, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((28, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), [])),
    (((37, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), [])),
    (((38, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((39, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((48, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((31, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((40, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((49, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((41, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), [])),
    (((50, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((56, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((42, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), [])),
    (((51, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((57, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), []))]

def table_2_32 : List Row8 := [
    (((43, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), [])),
    (((52, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((58, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((44, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), [])),
    (((53, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((59, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((45, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), [])),
    (((54, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), []))]

def table_2_40 : List Row8 := [
    (((60, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((46, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((55, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), [])),
    (((47, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((61, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((62, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((63, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int true), (.record (.int false) (.record (.int false) (.unit false))), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((69, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((70, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((71, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((72, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((73, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((74, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((75, [(.int true), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((76, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((77, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((78, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((79, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((80, [(.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((81, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.unit ())))) [(.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byMut, (.int ())), (.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ())))), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.unit ()), (.unit ()), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 77), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 78), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 79), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 80), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 81)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16 ++ table_2_24 ++ table_2_32 ++ table_2_40),
  (table_3_0 ++ table_3_8),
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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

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

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (by rfl)))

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
end Core0.OgApartView

namespace Core0.OgApartViewBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 3 11)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 10)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 12),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (3, [])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeExpr (.call 8 [(.takeExpr (.call 7 [(.lend (.Via 1 []))]))]))]) (.store (.Via 0 []) 16)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 18),
    (.declare 2 19),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (2, [])) 20)),
    (.eval (.call 9 [(.lend (.Owner (2, [])))]) (.test 21 31)),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.perform (.watch 4 (2, [.Snd, .Fst]) []) 23),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (2, [])) 24)),
    (.declare 4 25),
    (.perform (.touch 4) 26),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 27)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (4, [])))]) (.ignore 28)),
    (.perform (.last 4) 29),
    (.perform (.last 4) 30),
    (.fallTo 33),
    (.openRegion .block 32),
    (.fallTo 33),
    (.perform (.last 4) 34),
    (.perform (.last 4) 35),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 39)),
    (.declare 1 40),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 41)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 42)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 43),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int true) (.record (.int true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((14, [(.int false), (.int false)]), []), (([], []), [])),
    (((15, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false)]), []), (([], []), [])),
    (((18, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((31, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((32, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((23, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]), (([(4, (.loan (.loc (2, [.Snd, .Fst]))))], [(4, [])]), [])),
    (((33, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((34, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((36, [(.int false), (.int false)]), []), (([], []), [])),
    (((37, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((38, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((44, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((45, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((46, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((47, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((48, [(.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((49, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.unit ())))) [(.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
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
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgApartViewBad

namespace Core0.OgAssignBuilt
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 []))]) (.store (.Owner (2, [.Fst])) 4)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) (.store (.Owner (2, [.Snd])) 5)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 7),
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 9)),
    (.openRegion (.iter 9 9) 10),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.test 11 18)),
    (.openRegion .block 12),
    (.declare 3 13),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 14)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (3, [])))]) (.store (.Via 0 []) 15)),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 16)),
    (.fallTo 17),
    (.continueLoop),
    (.fallTo 19),
    (.eval (.call 7 [(.lend (.Via 0 []))]) .give),
    (.openRegion .block 21),
    (.declare 1 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (1, [])) 23)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (2)))]) (.test 24 30)),
    (.openRegion .block 25),
    (.declare 2 26),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (2, [])) 27)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (2, [.Snd, .Snd])) 28)),
    (.eval (.atom (.move (2, []))) (.store (.Owner (1, [])) 29)),
    (.fallTo 30),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) .give),
    (.openRegion .block 32),
    (.declare 2 33),
    (.eval (.call 9 []) (.store (.Owner (2, [])) 34)),
    (.eval (.call 10 [(.lend (.Owner (2, [])))]) (.ignore 35)),
    (.declare 3 36),
    (.eval (.atom (.move (2, []))) (.store (.Owner (3, [.Fst])) 37)),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Owner (3, [.Snd])) 38)),
    (.eval (.atom (.move (3, []))) (.store (.Via 0 []) 39)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.call 9 []) (.store (.Owner (0, [.Fst])) 43)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd])) 44))]

def code_44 : List Node := [
    (.declare 5 45),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (5, [])) 46)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 47)),
    (.declare 1 48),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (1, [])) 49)),
    (.declare 2 50),
    (.declare 6 51),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (6, [])) 52)),
    (.eval (.call 11 [(.takeExpr (.call 2 [(.lend (.Owner (6, [])))]))]) (.store (.Owner (2, [])) 53)),
    (.declare 7 54),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (7, [.Fst])) 55)),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (7, [.Snd])) 56)),
    (.eval (.atom (.move (7, []))) (.store (.Owner (1, [])) 57)),
    (.declare 3 58),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (3, [])) 59)),
    (.declare 4 60),
    (.declare 8 61),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (8, [])) 62)),
    (.eval (.call 1 [(.lend (.Owner (3, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (4, [])) 63)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 64),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 65),
    (.perform (.inspect (.copyInt (.Owner (1, [.Fst])))) 66)]

def code_66 : List Node := [
    (.perform (.inspect (.copyInt (.Owner (1, [.Snd])))) 67),
    (.perform (.inspect (.copyInt (.Owner (4, [.Fst])))) 68),
    (.perform (.inspect (.copyInt (.Owner (3, [.Snd])))) 69),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((18, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((19, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((16, [(.record (.int false) (.int false)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((17, [(.record (.int false) (.int false)), (.int false), (.int true), (.int false)]), [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((20, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((21, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((22, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((30, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((25, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((27, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((31, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((32, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((33, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((34, [(.record (.int false) (.int false)), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((35, [(.record (.int false) (.int false)), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((36, [(.record (.int false) (.int false)), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((37, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((38, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((39, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((40, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((41, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((42, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.int true) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((44, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((45, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((48, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((56, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_4_24 : List Row8 := [
    (((64, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((69, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((70, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((71, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((72, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((73, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((74, []), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((75, [(.int false)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((76, [(.record (.int true) (.record (.unit true) (.int true)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75), ((.mk [(.byTake, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8),
  (table_4_0 ++ table_4_8 ++ table_4_16 ++ table_4_24),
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
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 4 = true := by rfl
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
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 4 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 5 = true := by rfl
theorem frame_4_25 : segment (rows evidence 4) (check g own ph evidence 4) 25 5 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (
    OgRows.advance frame_4_25 (by rfl))))))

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
end Core0.OgAssignBuilt

namespace Core0.OgAssignBuiltBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 5)),
    (.declare 1 6),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [])) 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (2, [.Fst])) 9)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Fst, .Snd, .Fst])) 10)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [.Snd])) 11)),
    (.eval (.call 3 [(.lend (.Owner (2, [.Fst])))]) (.test 12 22)),
    (.openRegion .block 13),
    (.perform (.watch 4 (2, [.Fst, .Snd, .Fst]) []) 14),
    (.declare 4 15),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (4, [.Fst])) 16)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [.Snd])) 17)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (2, [])) 18)),
    (.perform (.touch 4) 19),
    (.perform (.last 4) 20),
    (.perform (.last 4) 21),
    (.fallTo 24)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.fallTo 24),
    (.perform (.last 4) 25),
    (.perform (.inspect (.copyInt (.Owner (2, [.Snd])))) 26),
    (.perform (.last 4) 27),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.int false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.int false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.int false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.int true), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.int true), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int false)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), []))]

def table_0_16 : List Row8 := [
    (((24, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), [])),
    (((25, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int false))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), [])),
    (((26, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), [])),
    (((27, [(.int false), (.int true), (.record (.record (.int true) (.record (.int true) (.unit true))) (.int true)), (.unit false), (.record (.record (.int false) (.record (.int false) (.unit false))) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((30, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.record (.int ()) (.record (.int ()) (.unit ()))) (.int ())), (.unit ()), (.record (.record (.int ()) (.record (.int ()) (.unit ()))) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgAssignBuiltBad
