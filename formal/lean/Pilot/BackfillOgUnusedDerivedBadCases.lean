import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgUnusedDerivedBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))) (.int (0))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [.Snd, .Snd, .Fst, .Snd, .Snd, .Fst])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Fst, .Snd, .Snd, .Snd])) 7)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 8)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 9 48)),
    (.openRegion .block 10),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Fst, .Fst]) 11),
    (.perform (.watch 4 (0, [.Snd, .Snd]) [.Fst, .Snd, .Fst]) 12),
    (.perform (.watch 5 (0, [.Snd, .Snd]) [.Fst, .Snd, .Snd, .Fst]) 13),
    (.perform (.watch 6 (0, [.Snd, .Snd]) [.Fst, .Snd, .Snd, .Snd]) 14),
    (.perform (.watch 7 (0, [.Snd, .Snd]) [.Snd]) 15),
    (.eval (.call 3 [(.lend (.Owner (0, [.Snd, .Snd, .Fst])))]) (.test 16 42)),
    (.openRegion .block 17),
    (.perform (.watch 8 (0, [.Snd, .Snd, .Fst, .Snd, .Snd]) [.Fst]) 18),
    (.perform (.watch 9 (0, [.Snd, .Snd, .Fst, .Snd, .Snd]) [.Snd]) 19),
    (.perform (.last 3) 20),
    (.perform (.last 4) 21),
    (.perform (.last 5) 22)]

def code_22 : List Node := [
    (.perform (.last 6) 23),
    (.perform (.last 7) 24),
    (.openRegion .block 25),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))) (.int (0))))))) (.store (.Owner (0, [])) 26)),
    (.perform (.touch 8) 27),
    (.perform (.last 8) 28),
    (.perform (.last 9) 29),
    (.fallTo 30),
    (.perform (.last 8) 31),
    (.perform (.last 9) 32),
    (.fallTo 33),
    (.perform (.last 3) 34),
    (.perform (.last 4) 35),
    (.perform (.last 5) 36),
    (.perform (.last 6) 37),
    (.perform (.last 7) 38),
    (.fallTo 48),
    (.perform (.last 8) 40),
    (.perform (.last 9) 41),
    (.fallTo 42),
    (.perform (.last 3) 43),
    (.perform (.last 4) 44)]

def code_44 : List Node := [
    (.perform (.last 5) 45),
    (.perform (.last 6) 46),
    (.perform (.last 7) 47),
    (.fallTo 48),
    (.perform (.last 3) 49),
    (.perform (.last 4) 50),
    (.perform (.last 5) 51),
    (.perform (.last 6) 52),
    (.perform (.last 7) 53),
    (.perform (.last 8) 54),
    (.perform (.last 9) 55),
    (.perform (.last 3) 56),
    (.perform (.last 4) 57),
    (.perform (.last 5) 58),
    (.perform (.last 6) 59),
    (.perform (.last 7) 60),
    (.perform (.last 8) 61),
    (.perform (.last 9) 62),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))) (.int false)))), (.unit false), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))) (.int false)))), (.unit false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))) (.int false)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((48, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((49, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Fst, .Fst])]), [])),
    (((50, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd]))))], [(4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), [])),
    (((51, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((13, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd]))))], [(5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), [])),
    (((52, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd]))))], [(6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), [])),
    (((53, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), [])),
    (((54, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), [])),
    (((42, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []))]

def table_0_24 : List Row8 := [
    (((55, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), [])),
    (((43, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst])]), [])),
    (((56, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), [])),
    (((44, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst])]), [])),
    (((57, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []))]

def table_0_32 : List Row8 := [
    (((45, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd])]), [])),
    (((58, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst])]), [])),
    (((46, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd])]), [])),
    (((59, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst])]), [])),
    (((47, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((60, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_40 : List Row8 := [
    (((22, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd])]), [])),
    (((61, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd])]), [])),
    (((62, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst])]), [])),
    (((25, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))) (.int true)))), (.unit false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst])]), []))]

def table_1_0 : List Row8 := [
    (((63, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((64, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))) (.int false))))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((65, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))) (.int ())))), (.unit ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24 ++ table_0_32 ++ table_0_40),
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
end Core0.OgUnusedDerivedBad

namespace Core0.OgViewBranch
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 3 5)),
    (.openRegion .block 4),
    (.returnView 0 [.Fst]),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 6 8)),
    (.openRegion .block 7),
    (.returnView 0 [.Fst]),
    (.openRegion .block 9),
    (.returnView 0 [.Fst]),
    (.openRegion .block 11),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.test 12 14)),
    (.openRegion .block 13),
    (.returnView 0 [.Fst]),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd]))]) (.test 15 17)),
    (.openRegion .block 16),
    (.returnView 0 [.Fst]),
    (.openRegion .block 18),
    (.returnView 0 [.Fst]),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 22))]

def code_22 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.unit ()) (.unit ())))))) (.store (.Owner (0, [.Snd])) 23)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.bindView 24)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 25),
    (.endChild 26),
    (.fallTo 27),
    (.declare 1 28),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.unit ()) (.record (.unit ()) (.unit ())))))) (.store (.Owner (1, [])) 29)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.bindView 30)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 31),
    (.endChild 32),
    (.fallTo 33),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst])))]) (.ignore 34)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.bindView 35)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 36),
    (.endChild 37),
    (.fallTo 38),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((10, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), []), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((18, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false)))))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), []), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((25, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((33, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.record (.int true) (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))), (.record (.int true) (.record (.unit true) (.record (.unit true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((39, [(.record (.int false) (.record (.unit false) (.record (.unit false) (.unit false))))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((40, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((41, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((42, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.unit ())))))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.unit ()))))))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.unit ()))))), (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.unit ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.unit ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 4 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (by rfl))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 4 = true := by rfl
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
  rfl
end Core0.OgViewBranch

namespace Core0.OgViewBranchBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.defer [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0))))] 3),
    (.eval (.call 2 [(.lend (.Via 0 [.Snd]))]) (.test 4 6)),
    (.openRegion .block 5),
    (.returnView 0 [.Fst]),
    (.openRegion .block 7),
    (.returnView 0 [.Fst]),
    (.openRegion .block 9),
    (.declare 0 10),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst])) 11)),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.unit ()))))) (.store (.Owner (0, [.Snd])) 12)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.bindView 13)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 14),
    (.endChild 15),
    (.fallTo 16),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0))))])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0))))])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0))))])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0))))])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0))))])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((8, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), []), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.int false) (.record (.unit false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.int true) (.record (.unit true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.int true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.int true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.int true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((14, [(.record (.int true) (.record (.int true) (.record (.unit true) (.unit true))))]), [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.int true) (.record (.unit true) (.unit true))))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.int true) (.record (.unit true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.record (.int false) (.record (.unit false) (.unit false)))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((18, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.record (.unit ()) (.unit ())))))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.record (.unit ()) (.unit ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgViewBranchBad

namespace Core0.OgViewField
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.returnView 1 [.Snd]),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.record (.int (3)) (.int (4))))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst])) 13)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 14),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((9, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [.Snd])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lChild .Shared (.loc (1, [.Snd])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((13, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.record (.int ()) (.int ())))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  rfl
end Core0.OgViewField

namespace Core0.OgViewListAlias
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (0, []) []) 7),
    (.perform (.alias 3 2) 8),
    (.perform (.watch 2 (3, []) []) 9),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 10)),
    (.perform (.touch 3) 11),
    (.perform (.last 3) 12),
    (.perform (.touch 2) 13),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.perform (.last 2) 16),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, [])))), (3, (.loan (.loc (0, []))))], [(2, []), (3, [])]), []))]

def table_1_0 : List Row8 := [
    (((17, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((18, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgViewListAlias

namespace Core0.OgViewListSort
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (2, []) []) 7),
    (.perform (.touch 2) 8),
    (.perform (.watch 3 (0, []) []) 9),
    (.perform (.touch 2) 10),
    (.perform (.touch 3) 11),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.perform (.touch 2) 13),
    (.perform (.touch 3) 14),
    (.perform (.last 2) 15),
    (.perform (.last 3) 16),
    (.perform (.last 2) 17),
    (.perform (.last 3) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []))]

def table_1_0 : List Row8 := [
    (((19, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((20, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgViewListSort

namespace Core0.OgViewRead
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
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 5 [(.lend (.Via 1 []))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 4 [(.lend (.Via 0 [])), (.lend (.Owner (4, [])))]))]) (.store (.Owner (2, [])) 14)),
    (.fallTo 15),
    (.continueLoop),
    (.fallTo 17),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 19),
    (.declare 3 20),
    (.declare 4 21),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 23 26)),
    (.openRegion .block 24),
    (.eval (.call 7 [(.lend (.Via 1 [])), (.takeLiteral (.int (0))), (.takeMove (2, []))]) (.store (.Owner (4, [])) 25)),
    (.fallTo 26),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (3, [])) 27)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 29),
    (.declare 0 30),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 31)),
    (.declare 1 32),
    (.declare 6 33),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (6, [])) 34)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (6, [.Fst])) 35)),
    (.eval (.atom (.lit (.int (7)))) (.store (.Owner (6, [.Snd, .Fst])) 36)),
    (.eval (.call 10 []) (.store (.Owner (6, [.Snd, .Snd])) 37)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.store (.Owner (1, [])) 38)),
    (.declare 2 39),
    (.declare 7 40),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (7, [])) 41)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (7, [.Fst])) 42)),
    (.eval (.atom (.lit (.int (9)))) (.store (.Owner (7, [.Snd, .Fst])) 43)),
    (.eval (.call 10 []) (.store (.Owner (7, [.Snd, .Snd])) 44))]

def code_44 : List Node := [
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (7, []))]) (.store (.Owner (2, [])) 45)),
    (.declare 3 46),
    (.eval (.call 10 []) (.store (.Owner (3, [])) 47)),
    (.declare 8 48),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (8, [])) 49)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (8, [.Fst])) 50)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (8, [.Snd])) 51)),
    (.eval (.call 11 [(.lend (.Owner (3, []))), (.takeMove (8, []))]) (.ignore 52)),
    (.declare 9 53),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (9, [])) 54)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (9, [.Fst])) 55)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (9, [.Snd])) 56)),
    (.eval (.call 11 [(.lend (.Owner (3, []))), (.takeMove (9, []))]) (.ignore 57)),
    (.declare 4 58),
    (.eval (.call 12 []) (.store (.Owner (4, [])) 59)),
    (.declare 5 60),
    (.declare 10 61),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (10, [])) 62)),
    (.eval (.call 2 [(.lend (.Owner (10, []))), (.lend (.Owner (4, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (5, [])) 63)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 64)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 65)),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false), (.unit false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int false), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int false), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int false), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((16, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((18, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false)]), []), (([], []), [])),
    (((19, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((20, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((27, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((25, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((26, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((27, [(.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((28, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((29, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((30, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((36, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((44, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((52, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_32 : List Row8 := [
    (((60, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((67, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((68, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((69, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((70, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((71, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((72, [(.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.int true)))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((73, []), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((74, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_12_0 : List Row8 := [
    (((75, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byTake, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69), ((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byTake, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24 ++ table_3_32),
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

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 2 = true := by rfl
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
theorem frame_3_30 : segment (rows evidence 3) (check g own ph evidence 3) 30 5 = true := by rfl
theorem frame_3_35 : segment (rows evidence 3) (check g own ph evidence 3) 35 4 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (
    OgRows.advance frame_3_25 (
    OgRows.advance frame_3_30 (
    OgRows.advance frame_3_35 (by rfl))))))))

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
end Core0.OgViewRead

namespace Core0.OgViewReadBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 7)),
    (.declare 1 8),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) (.store (.Owner (2, [])) 10)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [.Fst])) 11)),
    (.eval (.atom (.lit (.int (7)))) (.store (.Owner (2, [.Snd, .Fst])) 12)),
    (.eval (.call 6 []) (.store (.Owner (2, [.Snd, .Snd])) 13)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeMove (2, []))]) (.store (.Owner (1, [])) 14)),
    (.eval (.call 0 [(.takeMove (0, []))]) (.ignore 15)),
    (.declare 3 16),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 17)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 19),
    (.eval (.call 1 []) (.ignore 20)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int true) (.int true))]), []), (([], []), [])),
    (((2, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.record (.int true) (.int true)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((18, []), []), (([], []), [])),
    (((19, []), [((.lOpen .block), [])]), (([], []), [])),
    (((20, []), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((21, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((22, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((23, [(.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.int true)))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((24, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((25, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [(.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byTake, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgViewReadBad

namespace Core0.OgViewReturnBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 3 11),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 12)),
    (.perform (.watch 3 (1, []) []) 13),
    (.openRegion (.iter 13 13) 14),
    (.perform (.touch 3) 15),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 16 22)),
    (.openRegion .block 17),
    (.declare 4 18),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeExpr (.call 0 [(.takeMove (1, []))])), (.takeExpr (.call 1 [(.lend (.Owner (3, [])))]))]) (.store (.Owner (4, [])) 19)),
    (.perform (.last 3) 20),
    (.eval (.atom (.move (4, []))) .give),
    (.continueLoop)]

def code_22 : List Node := [
    (.perform (.last 3) 23),
    (.fallTo 24),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 28)),
    (.declare 1 29),
    (.eval (.call 8 []) (.store (.Owner (1, [])) 30)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.takeLiteral (.int (4)))]) (.ignore 31)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 32)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.int (0)))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int true), (.int false)]), []), (([], []), [])),
    (((2, [(.int true), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((9, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])),
    (((14, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])),
    (((15, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])),
    (((16, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), []))]

def table_2_8 : List Row8 := [
    (((22, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])),
    (((17, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])),
    (((23, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])),
    (((24, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.record (.int false) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.int true) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.int true) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((33, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((34, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((35, [(.record (.int false) (.record (.int false) (.int false))), (.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((36, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((37, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((38, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byTake, (.int ()))] (.owned (.int ())) [(.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.int ())))), (.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [] (.owned (.record (.int ()) (.record (.int ()) (.int ())))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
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
end Core0.OgViewReturnBad
