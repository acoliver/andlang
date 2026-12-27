import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgCopyTake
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
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.unit ())))))) (.store (.Owner (4, [])) 8)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [.Snd, .Fst])) 9)),
    (.fallTo 23),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 11 20)),
    (.openRegion .block 12),
    (.declare 2 13),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (2, [])) 14)),
    (.declare 3 15),
    (.eval (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Fst, .Snd]))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.unit ())))))) (.store (.Owner (4, [])) 17)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Fst])) 18)),
    (.eval (.call 4 [(.lend (.Owner (3, [])))]) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Snd])) 19)),
    (.fallTo 23),
    (.openRegion .block 21),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.unit ())))))) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 25),
    (.declare 1 26),
    (.eval (.call 5 [(.lend (.Owner (0, [.Snd]))), (.lend (.Owner (0, [.Fst])))]) (.store (.Owner (1, [])) 27)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 29),
    (.declare 0 30),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 31)),
    (.declare 1 32),
    (.eval (.atom (.lit (.record (.int (1)) (.int (4))))) (.store (.Owner (1, [])) 33)),
    (.declare 8 34),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (8, [])) 35)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (8, [.Fst])) 36)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (8, [.Snd])) 37)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeMove (8, []))]) (.ignore 38)),
    (.declare 2 39),
    (.declare 9 40),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (9, [])) 41)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (9, [.Fst])) 42)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (9, [.Snd])) 43)),
    (.eval (.call 1 [(.takeMove (9, []))]) (.store (.Owner (2, [])) 44))]

def code_44 : List Node := [
    (.declare 3 45),
    (.declare 10 46),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (10, [])) 47)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 48),
    (.eval (.call 1 [(.takeMove (10, []))]) (.store (.Owner (3, [])) 49)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (2, [])) 50)),
    (.declare 4 51),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.record (.int (0)) (.record (.int (0)) (.int (0)))) (.unit ())))))) (.store (.Owner (4, [])) 52)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Fst])) 53)),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Snd])) 54)),
    (.declare 5 55),
    (.eval (.call 0 [(.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 56)),
    (.eval (.call 3 [(.lend (.Owner (5, [])))]) (.test 57 68)),
    (.openRegion .block 58),
    (.declare 6 59),
    (.eval (.call 4 [(.lend (.Owner (5, [.Snd, .Snd, .Fst, .Snd])))]) (.store (.Owner (6, [])) 60)),
    (.declare 7 61),
    (.declare 11 62),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (11, [])) 63)),
    (.eval (.atom (.copyInt (.Owner (6, [.Fst])))) (.store (.Owner (11, [.Fst])) 64)),
    (.eval (.atom (.copyInt (.Owner (6, [.Snd])))) (.store (.Owner (11, [.Snd])) 65)),
    (.eval (.call 1 [(.takeMove (11, []))]) (.store (.Owner (7, [])) 66))]

def code_66 : List Node := [
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (2, [])) 67)),
    (.fallTo 68),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 69),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.ignore 70)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((23, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.int false), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true))))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((24, [(.record (.int true) (.int true)), (.int false)]), []), (([], []), [])),
    (((25, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((27, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((28, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((29, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((30, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((36, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((44, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_24 : List Row8 := [
    (((52, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_32 : List Row8 := [
    (((69, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((70, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_40 : List Row8 := [
    (((65, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.record (.int true) (.record (.record (.int true) (.record (.int true) (.int true))) (.unit true)))), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((71, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.record (.int false) (.int false))) (.unit false))))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((72, [(.record (.int false) (.int false))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((73, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((74, []), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((75, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((76, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ())))))] (.owned (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ()))))) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ())))), (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ())))), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.record (.int ()) (.int ()))) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76)]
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
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (by rfl)))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 5 = true := by rfl
theorem frame_2_25 : segment (rows evidence 2) (check g own ph evidence 2) 25 5 = true := by rfl
theorem frame_2_30 : segment (rows evidence 2) (check g own ph evidence 2) 30 5 = true := by rfl
theorem frame_2_35 : segment (rows evidence 2) (check g own ph evidence 2) 35 5 = true := by rfl
theorem frame_2_40 : segment (rows evidence 2) (check g own ph evidence 2) 40 3 = true := by rfl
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
end Core0.OgCopyTake

namespace Core0.OgCopyTakeBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Owner (0, [.Snd]))), (.lend (.Owner (0, [.Fst])))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.atom (.lit (.record (.int (1)) (.int (4))))) (.store (.Owner (0, [])) 8)),
    (.perform (.watchMut 3 (0, []) []) 9),
    (.declare 2 10),
    (.declare 3 11),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 12)),
    (.eval (.atom (.copyInt (.Owner (0, [.Fst])))) (.store (.Owner (3, [.Fst])) 13)),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (3, [.Snd])) 14)),
    (.eval (.call 0 [(.takeMove (3, []))]) (.store (.Owner (2, [])) 15)),
    (.perform (.lastMut 3) 16),
    (.openRegion .block 17),
    (.openRegion .block 18),
    (.eval (.call 3 [(.lend (.Owner (0, [.Snd]))), (.takeLiteral (.int (1)))]) (.store (.Owner (0, [.Snd])) 19)),
    (.fallTo 20),
    (.fallTo 21),
    (.perform (.watchMut 3 (0, []) []) 22)]

def code_22 : List Node := [
    (.perform (.lastMut 3) 23),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 24),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int true) (.int true)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.int false) (.int false)), (.unit false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((10, [(.record (.int true) (.int true)), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((11, [(.record (.int true) (.int true)), (.unit false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((12, [(.record (.int true) (.int true)), (.unit false), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_2_0 : List Row8 := [
    (((26, [(.int false), (.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((27, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.unit ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgCopyTakeBad

namespace Core0.OgCopyUnitBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.unit ()))) (.store (.Owner (0, [])) 6)),
    (.perform (.watchMut 3 (0, []) []) 7),
    (.declare 2 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.unit ()))) (.store (.Owner (3, [])) 10)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 11)),
    (.eval (.call 0 [(.takeMove (3, []))]) (.store (.Owner (2, [])) 12)),
    (.perform (.lastMut 3) 13),
    (.openRegion .block 14),
    (.openRegion .block 15),
    (.eval (.atom (.lit (.unit ()))) (.store (.Owner (0, [])) 16)),
    (.fallTo 17),
    (.fallTo 18),
    (.perform (.watchMut 3 (0, []) []) 19),
    (.perform (.lastMut 3) 20),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.unit true)]), []), (([], []), [])),
    (((2, [(.unit true)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.unit false), (.unit false), (.int false), (.unit false)]), []), (([], []), [])),
    (((4, [(.unit false), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.unit false), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.unit true), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.unit true), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((8, [(.unit true), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((9, [(.unit true), (.unit false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((10, [(.unit true), (.unit false), (.int false), (.unit true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_2_0 : List Row8 := [
    (((22, [(.unit false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.unit ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.unit ()), (.unit ()), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [(.byBorrow, (.unit ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgCopyUnitBad

namespace Core0.OgCopyUnits
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.unit ()) (.unit ())))) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 3 (0, []) []) 5),
    (.declare 2 6),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 7)),
    (.perform (.lastMut 3) 8),
    (.openRegion .block 9),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.record (.unit ()) (.unit ())))) (.store (.Owner (0, [])) 11)),
    (.fallTo 12),
    (.fallTo 13),
    (.perform (.watchMut 3 (0, []) []) 14),
    (.perform (.lastMut 3) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.unit ()) (.unit ())))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.unit false) (.unit false)), (.unit false), (.record (.unit false) (.unit false))]), []), (([], []), [])),
    (((2, [(.record (.unit false) (.unit false)), (.unit false), (.record (.unit false) (.unit false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.unit false) (.unit false)), (.unit false), (.record (.unit false) (.unit false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.unit true) (.unit true)), (.unit false), (.record (.unit false) (.unit false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.unit true) (.unit true)), (.unit false), (.record (.unit false) (.unit false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])])),
    (((6, [(.record (.unit true) (.unit true)), (.unit false), (.record (.unit false) (.unit false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [(.mk 3 (0, []) [])]))]

def table_1_0 : List Row8 := [
    (((16, [(.record (.unit false) (.unit false))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.unit ()) (.unit ())), (.unit ()), (.record (.unit ()) (.unit ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.unit ()) (.unit ())))] (.owned (.record (.unit ()) (.unit ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgCopyUnits

namespace Core0.OgCopyViewBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.returnView 1 []),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 8)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (42)))]) (.ignore 9)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.takeMove (1, []))]) (.bindView 10)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 11),
    (.endChild 12),
    (.fallTo 13),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.int true)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((14, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((15, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ())), (.byBorrow, (.int ())), (.byTake, (.int ()))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgCopyViewBad

namespace Core0.OgDeferWriteBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1)) (.int (2))))]) (.ignore 7)),
    (.declare 3 8),
    (.perform (.inspect (.copyInt (.Via 0 []))) 9),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.test 10 17)),
    (.openRegion .block 11),
    (.eval (.call 0 [(.takeMove (1, []))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 14)),
    (.fallTo 15),
    (.fallTo 29),
    (.fallTo 17),
    (.openRegion .block 18),
    (.declare 4 19),
    (.openRegion .block 20),
    (.defer [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4))))] 21),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (4, [])) 22))]

def code_22 : List Node := [
    (.fallTo 23),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 24),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 25)),
    (.declare 2 26),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 27)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (3, [])) 28)),
    (.fallTo 29),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 31),
    (.declare 0 32),
    (.declare 1 33),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [])) 34)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 35)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 36),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int true)]), []), (([], []), [])),
    (((2, [(.int true)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((17, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((20, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((20, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((27, [(.int false), (.int true), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_32 : List Row8 := [
    (((28, [(.int false), (.int true), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((30, [(.int false), (.int false)]), []), (([], []), [])),
    (((31, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((32, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((37, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((38, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((39, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((40, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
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
end Core0.OgDeferWriteBad

namespace Core0.OgDestructure
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeLiteral (.int (0))), (.lend (.Via 0 []))]) (.store (.Owner (1, [.Fst])) 4)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Snd])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 6 8),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (6, [])) 9)),
    (.declare 2 10),
    (.eval (.atom (.copyInt (.Owner (6, [.Fst])))) (.store (.Owner (2, [])) 11)),
    (.declare 3 12),
    (.eval (.atom (.copyInt (.Owner (6, [.Snd])))) (.store (.Owner (3, [])) 13)),
    (.declare 7 14),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (7, [])) 15)),
    (.declare 4 16),
    (.eval (.atom (.copyInt (.Owner (7, [.Fst])))) (.store (.Owner (4, [])) 17)),
    (.declare 5 18),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd])))) (.store (.Owner (5, [])) 19)),
    (.declare 8 20),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (4, []))), (.lend (.Owner (2, [])))])), (.takeExpr (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]))]) (.store (.Owner (8, [])) 21)),
    (.eval (.atom (.move (8, []))) .give)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.declare 1 24),
    (.eval (.atom (.move (0, [.Fst]))) (.store (.Owner (1, [])) 25)),
    (.declare 2 26),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (2, [])) 27)),
    (.declare 3 28),
    (.eval (.call 8 [(.takeExpr (.call 7 [(.lend (.Owner (1, [])))]))]) (.store (.Owner (3, [])) 29)),
    (.declare 4 30),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 31)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 33),
    (.declare 0 34),
    (.eval (.call 9 []) (.store (.Owner (0, [.Fst])) 35)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (0, [.Snd])) 36)),
    (.declare 3 37),
    (.eval (.atom (.move (0, []))) (.store (.Owner (3, [])) 38)),
    (.declare 1 39),
    (.eval (.atom (.move (3, [.Fst]))) (.store (.Owner (1, [])) 40)),
    (.declare 2 41),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd])))) (.store (.Owner (2, [])) 42)),
    (.declare 4 43),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (4, [])) 44))]

def code_44 : List Node := [
    (.declare 5 45),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (5, [])) 46)),
    (.eval (.call 1 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.ignore 47)),
    (.declare 6 48),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 49)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (6, [.Fst])) 50)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [.Snd])) 51)),
    (.eval (.call 2 [(.takeMove (6, []))]) (.ignore 52)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((14, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, [(.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((23, [(.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((25, [(.record (.int false) (.int true)), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((26, [(.record (.int false) (.int true)), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((27, [(.record (.int false) (.int true)), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((28, [(.record (.int false) (.int true)), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.record (.int false) (.int true)), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((30, [(.record (.int false) (.int true)), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((31, [(.record (.int false) (.int true)), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((32, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((33, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((34, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.int true) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((37, [(.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.int false) (.int false)), (.int false), (.int false), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((40, [(.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.record (.int false) (.int false)), (.int true), (.int false), (.record (.int false) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int true), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((48, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.record (.int false) (.int false)), (.int true), (.int true), (.record (.int false) (.int true)), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.record (.int false) (.int false)), (.int false), (.int true), (.record (.int false) (.int true)), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.record (.int false) (.int false)), (.int false), (.int true), (.record (.int false) (.int true)), (.int true), (.int true), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.record (.int false) (.int false)), (.int false), (.int true), (.record (.int false) (.int true)), (.int true), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((53, [(.int true), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((54, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((55, [(.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((56, [(.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((57, [(.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((58, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byTake, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8 ++ table_3_16),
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
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 1 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (by rfl)))))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgDestructure

namespace Core0.OgDestructureBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd])) 7)),
    (.perform (.watch 1 (0, [.Fst]) []) 8),
    (.declare 5 9),
    (.eval (.atom (.move (0, []))) (.store (.Owner (5, [])) 10)),
    (.declare 2 11),
    (.eval (.atom (.move (5, [.Fst]))) (.store (.Owner (2, [])) 12)),
    (.declare 3 13),
    (.eval (.atom (.move (5, [.Snd]))) (.store (.Owner (3, [])) 14)),
    (.perform (.touch 1) 15),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 16),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 17),
    (.perform (.last 1) 18),
    (.perform (.last 1) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int false)), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.int true)), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((20, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.unit ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgDestructureBad

namespace Core0.OgElementArg
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 []))]) (.store (.Via 0 [.Fst]) 7)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 11)),
    (.declare 1 12),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 13)),
    (.declare 2 14),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 15)),
    (.declare 4 16),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 17)),
    (.openRegion (.iter 17 17) 18),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 19 24)),
    (.openRegion .block 20),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeExpr (.call 0 [(.lend (.Owner (3, [])))]))]) (.store (.Owner (1, [])) 21)),
    (.fallTo 22)]

def code_22 : List Node := [
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (2, [])) 23)),
    (.continueLoop),
    (.fallTo 25),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 27),
    (.declare 0 28),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 29)),
    (.declare 3 30),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 31)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [.Fst])) 32)),
    (.eval (.call 8 []) (.store (.Owner (3, [.Snd])) 33)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 34)),
    (.declare 4 35),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 36)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (4, [.Fst])) 37)),
    (.eval (.call 8 []) (.store (.Owner (4, [.Snd])) 38)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 39)),
    (.declare 5 40),
    (.eval (.atom (.lit (.int (10)))) (.store (.Owner (5, [])) 41)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 42)),
    (.declare 1 43),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 44))]

def code_44 : List Node := [
    (.declare 2 45),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 46)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 47)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 48),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 49),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((8, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((16, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((24, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((22, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((26, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((34, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((42, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((50, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((51, [(.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((52, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((53, [(.int false), (.int false)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((54, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((55, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((56, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 51), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0 ++ table_3_8 ++ table_3_16),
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
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 4 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (by rfl)))))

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
end Core0.OgElementArg

namespace Core0.OgElementArgBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 []))]) (.store (.Via 0 [.Fst]) 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 7)),
    (.declare 0 8),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 9)),
    (.declare 3 10),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 11)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [.Fst])) 12)),
    (.eval (.call 3 []) (.store (.Owner (3, [.Snd])) 13)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 14)),
    (.perform (.watch 1 (0, []) []) 15),
    (.declare 4 16),
    (.eval (.atom (.lit (.int (10)))) (.store (.Owner (4, [])) 17)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.ignore 18)),
    (.perform (.touch 1) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((16, [(.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_0 : List Row8 := [
    (((22, [(.int false), (.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((24, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((25, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25)]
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
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgElementArgBad
