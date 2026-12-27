import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgOrCopy
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 10)),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 9)),
    (.fallTo 23),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 11 20)),
    (.openRegion .block 12),
    (.declare 2 13),
    (.declare 3 14),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (2, [])) 15)),
    (.eval (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Snd]))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (2, [])) 17)),
    (.eval (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Snd, .Snd, .Fst, .Snd]))]) (.store (.Owner (3, [])) 18)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [.Snd])))]) (.store (.Owner (4, [])) 19)),
    (.fallTo 23),
    (.openRegion .block 21),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 25),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 26 33)),
    (.openRegion .block 27),
    (.declare 1 28),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 30)),
    (.declare 2 31),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2)))]) (.store (.Owner (2, [])) 32)),
    (.eval (.atom (.move (2, []))) .give),
    (.eval (.atom (.lit (.int (-1 : Int)))) .give),
    (.openRegion .block 35),
    (.declare 0 36),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 37)),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.ignore 38)),
    (.declare 1 39),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (3)) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (0))))))))) (.store (.Owner (1, [])) 40)),
    (.declare 2 41),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (4)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (0))))))))) (.store (.Owner (2, [])) 42)),
    (.declare 3 43),
    (.eval (.atom (.lit (.record (.int (3)) (.record (.int (0)) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.record (.record (.int (1)) (.record (.int (0)) (.int (5)))) (.int (0))))))))) (.store (.Owner (3, [])) 44))]

def code_44 : List Node := [
    (.declare 4 45),
    (.eval (.atom (.lit (.record (.int (4)) (.record (.int (0)) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.int (0))))))))) (.store (.Owner (4, [])) 46)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (4, [.Snd, .Snd, .Snd, .Snd, .Snd])) 47)),
    (.declare 5 48),
    (.eval (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (1, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (1, [])))]))]) (.store (.Owner (5, [])) 49)),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.takeExpr (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (2, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (2, [])))]))]))]) (.store (.Owner (5, [])) 50)),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.takeExpr (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (3, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (3, [])))]))]))]) (.store (.Owner (5, [])) 51)),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.takeExpr (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (4, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (4, [])))]))]))]) (.store (.Owner (5, [])) 52)),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 53),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int true), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((23, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int true), (.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((24, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false)]), []), (([], []), [])),
    (((25, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((33, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((30, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((31, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((34, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), []), (([], []), [])),
    (((35, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((36, [(.int false), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((42, [(.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((50, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int false), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.record (.record (.int true) (.record (.int true) (.int true))) (.int true)))))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((54, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.record (.record (.int false) (.record (.int false) (.int false))) (.int false))))))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((55, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((56, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((57, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((58, []), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((59, [(.int false)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((60, [(.int true), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))))] (.owned (.int ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.int ())))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 59), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8 ++ table_2_16),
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

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgOrCopy

namespace Core0.OgOrCopyBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (4)) (.unit ())))))) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 4 (0, []) []) 5),
    (.declare 3 6),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.test 7 13)),
    (.openRegion .block 8),
    (.declare 2 9),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Fst])))) (.store (.Owner (2, [])) 10)),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (2, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 12)),
    (.fallTo 16),
    (.openRegion .block 14),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 15)),
    (.fallTo 16),
    (.perform (.lastMut 4) 17),
    (.openRegion .block 18),
    (.openRegion .block 19),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (7)) (.record (.int (0)) (.unit ())))))) (.store (.Owner (0, [])) 20)),
    (.fallTo 21),
    (.fallTo 22)]

def code_22 : List Node := [
    (.perform (.watchMut 4 (0, []) []) 23),
    (.perform (.lastMut 4) 24),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 4 (0, []) [])])),
    (((6, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [(.mk 4 (0, []) [])]))]

def table_1_0 : List Row8 := [
    (((26, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgOrCopyBad

namespace Core0.OgOrPattern
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 6)),
    (.fallTo 10),
    (.openRegion .block 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 9)),
    (.fallTo 10),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 1 13),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 14)),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 15 18)),
    (.openRegion .block 16),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 17)),
    (.fallTo 20),
    (.openRegion .block 19),
    (.fallTo 20),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 21 24)),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (10)))]) (.store (.Owner (1, [])) 23)),
    (.fallTo 24),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 28)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 29)),
    (.declare 1 30),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (3)) (.int (0))))))) (.store (.Owner (1, [])) 31)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 32)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 33)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.ignore 34)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((11, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), []), (([], []), [])),
    (((12, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((17, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((24, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((23, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((25, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), [])),
    (((26, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((33, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.record (.int true) (.record (.unit true) (.record (.int true) (.int true))))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((35, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((37, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0),
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (by rfl))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (by rfl)))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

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
  rfl
end Core0.OgOrPattern

namespace Core0.OgOrPatternBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 3 6),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 7)),
    (.declare 0 8),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 9)),
    (.eval (.call 2 []) (.store (.Owner (0, [.Snd, .Snd])) 10)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 11 17)),
    (.openRegion .block 12),
    (.perform (.watch 3 (0, [.Snd, .Snd]) []) 13),
    (.perform (.watch 2 (0, [.Snd, .Snd]) []) 14),
    (.perform (.last 3) 15),
    (.perform (.last 3) 16),
    (.fallTo 20),
    (.openRegion .block 18),
    (.perform (.watch 2 (3, []) []) 19),
    (.fallTo 20),
    (.perform (.last 3) 21),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 22))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 24)),
    (.fallTo 25),
    (.perform (.touch 2) 26),
    (.perform (.last 2) 27),
    (.perform (.last 3) 28),
    (.perform (.last 2) 29),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.int false)]), []), (([], []), [])),
    (((5, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((17, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, []), (3, [])]), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []))]

def table_1_16 : List Row8 := [
    (((21, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((16, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), [])),
    (((24, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []))]

def table_1_24 : List Row8 := [
    (((25, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), [])),
    (((26, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((27, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((29, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((30, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((31, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24),
  (table_2_0),
  (table_3_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgOrPatternBad

namespace Core0.OgOwnIndex
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (1)))]) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 11),
    (.declare 1 12),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 13)),
    (.declare 2 14),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 15)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 17),
    (.declare 0 18),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst])) 19)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Snd])) 20)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.int (4)))]) (.ignore 21)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd]))), (.takeExpr (.call 6 []))]) (.ignore 22))]

def code_22 : List Node := [
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 23)),
    (.eval (.call 0 [(.lend (.Owner (0, [.Fst])))]) (.ignore 24)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((8, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((10, [(.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((16, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((17, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((24, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((27, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((29, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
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
end Core0.OgOwnIndex

namespace Core0.OgOwnIndexBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.perform (.watch 1 (0, []) []) 8),
    (.declare 3 9),
    (.eval (.call 1 []) (.store (.Owner (3, [])) 10)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 11),
    (.eval (.atom (.move (3, []))) (.store (.Owner (0, [])) 12)),
    (.perform (.touch 1) 13),
    (.perform (.last 1) 14),
    (.perform (.last 1) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((16, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgOwnIndexBad

namespace Core0.OgOwnedFirst
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (1, [.Fst])) 4)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) (.store (.Owner (1, [.Snd])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 13),
    (.declare 3 14),
    (.eval (.call 10 [(.takeExpr (.call 8 [(.lend (.Owner (1, [.Snd]))), (.lend (.Via 0 [.Snd]))])), (.takeExpr (.call 9 [(.takeExpr (.call 6 [(.lend (.Via 2 []))]))]))]) (.store (.Owner (3, [])) 15)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 17),
    (.eval (.atom (.lit (.int (2)))) (.store (.Via 0 []) 18)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 20),
    (.declare 2 21),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 22))]

def code_22 : List Node := [
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 24),
    (.declare 0 25),
    (.eval (.call 11 []) (.store (.Owner (0, [])) 26)),
    (.declare 6 27),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 28)),
    (.eval (.call 11 []) (.store (.Owner (6, [.Fst])) 29)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (6, [.Snd])) 30)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 31)),
    (.declare 7 32),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (7, [])) 33)),
    (.eval (.call 11 []) (.store (.Owner (7, [.Fst])) 34)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (7, [.Snd])) 35)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeMove (7, []))]) (.ignore 36)),
    (.declare 1 37),
    (.eval (.call 11 []) (.store (.Owner (1, [.Fst])) 38)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Snd])) 39)),
    (.declare 2 40),
    (.declare 9 41),
    (.declare 8 42),
    (.borrow .Shared (.Owner (1, [])) 43),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (8, [])) 44))]

def code_44 : List Node := [
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeMove (8, [])), (.lend (.Owner (0, [])))]) (.store (.Owner (9, [])) 45)),
    (.endChild 46),
    (.fallTo 47),
    (.eval (.atom (.move (9, []))) (.store (.Owner (2, [])) 48)),
    (.declare 3 49),
    (.declare 11 50),
    (.declare 10 51),
    (.borrow .Shared (.Owner (1, [])) 52),
    (.eval (.call 13 [(.lend (.Owner (0, [])))]) (.store (.Owner (10, [])) 53)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeMove (10, [])), (.lend (.Owner (0, [])))]) (.store (.Owner (11, [])) 54)),
    (.endChild 55),
    (.fallTo 56),
    (.eval (.atom (.move (11, []))) (.store (.Owner (3, [])) 57)),
    (.declare 4 58),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 59)),
    (.declare 5 60),
    (.declare 12 61),
    (.eval (.call 3 [(.lend (.Owner (4, [])))]) (.store (.Owner (12, [])) 62)),
    (.eval (.call 4 [(.takeMove (12, [])), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 63)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 64),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 65),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 66)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((12, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.int false)]), []), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((16, [(.int false)]), []), (([], []), [])),
    (((17, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((19, [(.int true), (.int false), (.int false)]), []), (([], []), [])),
    (((20, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((22, [(.int true), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((23, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((24, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((25, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_5_8 : List Row8 := [
    (((31, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.record (.int true) (.int false)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_5_16 : List Row8 := [
    (((39, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_5_24 : List Row8 := [
    (((47, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_5_32 : List Row8 := [
    (((55, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_5_40 : List Row8 := [
    (((63, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]), (([], []), []))]

def table_6_0 : List Row8 := [
    (((67, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((68, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((69, [(.int false), (.int false)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((70, [(.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((71, [(.int true), (.int true)]), []), (([], []), []))]

def table_11_0 : List Row8 := [
    (((72, []), []), (([], []), []))]

def table_12_0 : List Row8 := [
    (((73, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_13_0 : List Row8 := [
    (((74, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byBorrow, (.record (.int ()) (.int ()))), (.byTake, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byTake, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 68), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 69), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 70), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0 ++ table_5_8 ++ table_5_16 ++ table_5_24 ++ table_5_32 ++ table_5_40),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0),
  (table_10_0),
  (table_11_0),
  (table_12_0),
  (table_13_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_5_0 : segment (rows evidence 5) (check g own ph evidence 5) 0 5 = true := by rfl
theorem frame_5_5 : segment (rows evidence 5) (check g own ph evidence 5) 5 5 = true := by rfl
theorem frame_5_10 : segment (rows evidence 5) (check g own ph evidence 5) 10 5 = true := by rfl
theorem frame_5_15 : segment (rows evidence 5) (check g own ph evidence 5) 15 5 = true := by rfl
theorem frame_5_20 : segment (rows evidence 5) (check g own ph evidence 5) 20 5 = true := by rfl
theorem frame_5_25 : segment (rows evidence 5) (check g own ph evidence 5) 25 5 = true := by rfl
theorem frame_5_30 : segment (rows evidence 5) (check g own ph evidence 5) 30 5 = true := by rfl
theorem frame_5_35 : segment (rows evidence 5) (check g own ph evidence 5) 35 5 = true := by rfl
theorem frame_5_40 : segment (rows evidence 5) (check g own ph evidence 5) 40 4 = true := by rfl
theorem frame_5 : (rows evidence 5).all (check g own ph evidence 5) = true :=
  OgRows.advance frame_5_0 (
    OgRows.advance frame_5_5 (
    OgRows.advance frame_5_10 (
    OgRows.advance frame_5_15 (
    OgRows.advance frame_5_20 (
    OgRows.advance frame_5_25 (
    OgRows.advance frame_5_30 (
    OgRows.advance frame_5_35 (
    OgRows.advance frame_5_40 (by rfl)))))))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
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
  · exact both (both (frame (by rfl) frame_5) (by rfl)) (by rfl)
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
end Core0.OgOwnedFirst

namespace Core0.OgOwnedFirstBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.declare 2 4),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 5)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 3 9),
    (.declare 4 10),
    (.eval (.call 6 [(.lend (.Owner (1, [.Snd]))), (.takeExpr (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]))]) (.store (.Owner (4, [])) 11)),
    (.eval (.call 7 [(.lend (.Owner (4, []))), (.lend (.Via 2 []))]) (.store (.Owner (3, [])) 12)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 16)),
    (.declare 2 17),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 18)),
    (.eval (.call 8 []) (.store (.Owner (2, [.Fst])) 19)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [.Snd])) 20)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (2, []))]) (.ignore 21)),
    (.declare 3 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 23)),
    (.eval (.call 8 []) (.store (.Owner (3, [.Fst])) 24)),
    (.eval (.atom (.lit (.int (4)))) (.store (.Owner (3, [.Snd])) 25)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 26)),
    (.declare 1 27),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (1, [])) 28)),
    (.declare 4 29),
    (.borrow .Shared (.Owner (0, [])) 30),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 31)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.takeMove (4, [])), (.lend (.Owner (1, [])))]) (.ignore 32)),
    (.endChild 33),
    (.fallTo 34),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.int true)), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((13, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((14, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((21, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((29, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((35, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((37, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((38, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((39, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((40, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((41, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byTake, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgOwnedFirstBad
