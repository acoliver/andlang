import Pilot.BackfillOgMatchMoveCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgMatchMove.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgMatchMove.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record (.record intT intT) (.record intT unitT)))) [(.record intT (.record (.record intT intT) (.record intT unitT)))]), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record (.record intT intT) (.record intT unitT))))] (.owned intT) [unitT, intT, intT, intT, intT]), 13),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record (.record intT intT) (.record intT unitT))), intT, intT, intT, (.record intT (.record (.record intT intT) (.record intT unitT))), intT, (.record intT (.record (.record intT intT) (.record intT unitT))), intT]), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 74),
    ((OgSpec.descriptor [] (.owned intT) []), 75),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 76),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 77),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 78),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) (.record intT unitT))))] (.owned intT) []), 79)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 4 9)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Fst, .Fst])) 7)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Snd, .Fst, .Snd])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (1, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 14),
    (.declare 4 15),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.test 16 26)),
    (.openRegion .block 17)] ++
    [
    (.perform (.watch 4 (0, [.Snd, .Fst, .Fst]) []) 18),
    (.declare 2 19),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Fst, .Snd])))) (.store (.Owner (2, [])) 20)),
    (.declare 5 21),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (0, [.Snd, .Fst, .Fst])))]))]) (.store (.Owner (5, [])) 22)),
    (.eval (.call 7 [(.lend (.Owner (5, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 23)),
    (.perform (.last 4) 24),
    (.perform (.last 4) 25),
    (.fallTo 35),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.test 27 32)),
    (.openRegion .block 28),
    (.declare 3 29),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (3, [])) 30)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 34))] ++
    [
    (.fallTo 35),
    (.perform (.last 4) 36),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 38),
    (.declare 1 39),
    (.declare 6 40),
    (.declare 7 41),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (7, [])) 42)),
    (.eval (.call 0 [(.lend (.Owner (7, [])))]) (.store (.Owner (6, [])) 43)),
    (.eval (.call 8 [(.lend (.Owner (6, [])))]) (.test 44 49)),
    (.openRegion .block 45),
    (.declare 0 46),
    (.eval (.atom (.move (6, [.Snd, .Fst, .Fst]))) (.store (.Owner (0, [])) 47)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 48)),
    (.fallTo 52),
    (.openRegion .block 50),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 51))] ++
    [
    (.fallTo 52),
    (.declare 2 53),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (4 : Int)) (.unit ())))))) (.store (.Owner (2, [])) 54)),
    (.declare 4 55),
    (.declare 8 56),
    (.eval (.atom (.move (2, []))) (.store (.Owner (8, [])) 57)),
    (.eval (.call 8 [(.lend (.Owner (8, [])))]) (.test 58 63)),
    (.openRegion .block 59),
    (.declare 3 60),
    (.eval (.atom (.copyInt (.Owner (8, [.Snd, .Snd, .Fst])))) (.store (.Owner (3, [])) 61)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 62)),
    (.fallTo 66),
    (.openRegion .block 64),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 65)),
    (.fallTo 66),
    (.declare 5 67),
    (.declare 9 68)] ++
    [
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (9, [])) 69)),
    (.eval (.call 1 [(.takeExpr (.call 0 [(.lend (.Owner (9, [])))]))]) (.store (.Owner (5, [])) 70)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 71),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 72),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 73),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgMatchMove.evidence = [
    [
    row 1 [off, (.record off (.record (.record off off) (.record off hole)))] [],
    row 2 [off, (.record off (.record (.record off off) (.record off hole)))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record (.record off off) (.record off hole)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record off (.record (.record off off) (.record off hole)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record off (.record (.record off off) (.record off hole)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, (.record off (.record (.record off off) (.record off hole)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, (.record off (.record (.record off off) (.record off hole)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 11 [off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 12 [off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true))))] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 13 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [],
    row 14 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [])],
    row 15 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 16 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 26 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 17 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 27 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 32 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 18 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), []),
    row 28 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 33 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 19 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), []),
    row 29 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 34 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 20 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), []),
    row 30 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 35 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 21 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), []),
    row 31 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 36 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 22 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), []),
    row 23 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Fst, .Fst]))))], [(4, [])]), []),
    row 24 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 25 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), hole, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]],
    [
    row 37 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record off (.record (.record off off) (.record off hole))), off, (.record off (.record (.record off off) (.record off hole))), off] [],
    row 38 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record off (.record (.record off off) (.record off hole))), off, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [])],
    row 39 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record off (.record (.record off off) (.record off hole))), off, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 40 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record off (.record (.record off off) (.record off hole))), off, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1)])],
    row 41 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record off (.record (.record off off) (.record off hole))), off, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 42 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record off (.record (.record off off) (.record off hole))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 43 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 44 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 49 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 45 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]] ++
    [
    row 50 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 46 [off, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 51 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 47 [onBit, off, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 52 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 48 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 53 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 52 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 54 [off, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 53 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]] ++
    [
    row 55 [off, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 54 [off, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 56 [off, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 55 [off, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 57 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 56 [off, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record off (.record (.record off off) (.record off hole))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 58 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 63 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 57 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 59 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]] ++
    [
    row 64 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 58 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 63 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 60 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 65 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 59 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 64 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 61 [off, onBit, (.record off (.record (.record off off) (.record off hole))), onBit, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 66 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 60 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]] ++
    [
    row 65 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 62 [off, onBit, (.record off (.record (.record off off) (.record off hole))), onBit, onBit, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 67 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 61 [off, onBit, (.record off (.record (.record off off) (.record off hole))), onBit, off, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 66 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 68 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 62 [off, onBit, (.record off (.record (.record off off) (.record off hole))), onBit, onBit, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 67 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 69 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 68 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]] ++
    [
    row 70 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 69 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, off, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 71 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 70 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 72 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 71 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 73 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 72 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])],
    row 73 [off, onBit, (.record off (.record (.record off off) (.record off hole))), off, onBit, onBit, (.record onBit (.record (.record off onBit) (.record onBit (.unit true)))), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 5), (.retireLocal 8), (.retireLocal 4), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1)])]],
    [
    row 74 [off, onBit] []],
    [
    row 75 [] []],
    [
    row 76 [off] []],
    [
    row 77 [onBit] []],
    [
    row 78 [off, off] []],
    [
    row 79 [(.record off (.record (.record off off) (.record off hole)))] []]] := by rfl

theorem request_eq : request OgMatchMove.ifc OgMatchMove.own OgMatchMove.ph OgMatchMove.main_rows
    OgMatchMove.start OgMatchMove.result OgMatchMove.after := rfl

theorem verdict_type : validate11 OgMatchMove.g OgMatchMove.ifc OgMatchMove.own OgMatchMove.ph
    OgMatchMove.evidence 0 OgMatchMove.start OgMatchMove.main_rows OgMatchMove.result OgMatchMove.after = true :=
  OgMatchMove.verdict

end Core0.OgMatchMove.Contracts

namespace Core0.OgMatchText.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgMatchText.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) [intT, intT]), 16),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 29),
    ((OgSpec.descriptor [] (.owned intT) [intT, unitT, intT, intT]), 40),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT]), 66),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 78),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 79),
    ((OgSpec.descriptor [] (.owned intT) []), 80),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 81)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.ignore 4)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 5 8)),
    (.openRegion .block 6),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 7)),
    (.fallTo 15),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 11)),
    (.fallTo 15),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (1, [])) 14)),
    (.fallTo 15),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 17)] ++
    [
    (.declare 0 18),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 19)),
    (.declare 1 20),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0 : Int)))]) (.test 22 25)),
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 24)),
    (.fallTo 28),
    (.openRegion .block 26),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 27)),
    (.fallTo 28),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 30),
    (.declare 1 31),
    (.perform (.inspect (.copyInt (.Via 0 []))) 32),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 33 36)),
    (.openRegion .block 34)] ++
    [
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 35)),
    (.fallTo 39),
    (.openRegion .block 37),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 38)),
    (.fallTo 39),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 41),
    (.declare 3 42),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 43)),
    (.declare 0 44),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 45)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeExpr (.call 7 []))]) (.ignore 46)),
    (.perform (.watch 1 (0, []) []) 47),
    (.declare 2 48),
    (.perform (.touch 1) 49),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 50)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0 : Int)))]) (.test 51 54))] ++
    [
    (.openRegion .block 52),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 53)),
    (.fallTo 61),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0 : Int)))]) (.test 55 58)),
    (.openRegion .block 56),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [])) 57)),
    (.fallTo 61),
    (.openRegion .block 59),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [])) 60)),
    (.fallTo 61),
    (.perform (.touch 1) 62),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (2, [])) 63)),
    (.perform (.last 1) 64),
    (.perform (.last 1) 65),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 67),
    (.declare 1 68)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 69)),
    (.declare 0 70),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 71)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 72),
    (.declare 2 73),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [])) 74)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.ignore 75)),
    (.eval (.call 3 []) (.ignore 76)),
    (.eval (.call 1 []) (.ignore 77)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgMatchText.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 12 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 10 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 13 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 15 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 11 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 14 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 16 [off, off] [],
    row 17 [off, off] [((.lOpen .block), [])],
    row 18 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 21 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 23 [onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 24 [onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 27 [onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 28 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 29 [off, off] [],
    row 30 [off, off] [((.lOpen .block), [])],
    row 31 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 32 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 33 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 36 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 34 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 37 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 35 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 38 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 39 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 40 [off, hole, off, off] [],
    row 41 [off, hole, off, off] [((.lOpen .block), [])],
    row 42 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 43 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 44 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 45 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 46 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 47 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 48 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 49 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 50 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 51 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 54 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 52 [onBit, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 55 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 58 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 53 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 56 [onBit, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 59 [onBit, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 61 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 57 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 60 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 62 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 63 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 64 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 65 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 66 [off, off, off] [],
    row 67 [off, off, off] [((.lOpen .block), [])],
    row 68 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 69 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 70 [off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 71 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 72 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 73 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 74 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 75 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]] ++
    [
    row 76 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 77 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]],
    [
    row 78 [off] []],
    [
    row 79 [off, onBit] []],
    [
    row 80 [] []],
    [
    row 81 [off, onBit] []]] := by rfl

theorem request_eq : request OgMatchText.ifc OgMatchText.own OgMatchText.ph OgMatchText.main_rows
    OgMatchText.start OgMatchText.result OgMatchText.after := rfl

theorem verdict_type : validate11 OgMatchText.g OgMatchText.ifc OgMatchText.own OgMatchText.ph
    OgMatchText.evidence 0 OgMatchText.start OgMatchText.main_rows OgMatchText.result OgMatchText.after = true :=
  OgMatchText.verdict

end Core0.OgMatchText.Contracts

namespace Core0.OgMatchTextBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgMatchTextBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned intT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) []), 21),
    ((OgSpec.descriptor [] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 25),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 26),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 28)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.ignore 7)),
    (.perform (.watch 1 (0, []) []) 8),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 9)),
    (.declare 3 10),
    (.perform (.touch 1) 11),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0 : Int)))]) (.test 13 16)),
    (.openRegion .block 14),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 15)),
    (.fallTo 19),
    (.openRegion .block 17)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 18)),
    (.fallTo 19),
    (.perform (.last 1) 20),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 22),
    (.eval (.call 0 []) (.ignore 23)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgMatchTextBad.evidence = [
    [
    row 1 [off, hole, off, off] [],
    row 2 [off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 8 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 21 [] [],
    row 22 [] [((.lOpen .block), [])],
    row 23 [] [((.lOpen .block), [])]],
    [
    row 24 [] []],
    [
    row 25 [off, onBit] []],
    [
    row 26 [off] []],
    [
    row 27 [off] []],
    [
    row 28 [off, onBit] []]] := by rfl

theorem request_eq : request OgMatchTextBad.ifc OgMatchTextBad.own OgMatchTextBad.ph OgMatchTextBad.main_rows
    OgMatchTextBad.start OgMatchTextBad.result OgMatchTextBad.after := rfl

theorem verdict_type : validate11 OgMatchTextBad.g OgMatchTextBad.ifc OgMatchTextBad.own OgMatchTextBad.ph
    OgMatchTextBad.evidence 0 OgMatchTextBad.start OgMatchTextBad.main_rows OgMatchTextBad.result OgMatchTextBad.after = false :=
  OgMatchTextBad.verdict

end Core0.OgMatchTextBad.Contracts

namespace Core0.OgMatchViewBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgMatchViewBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT intT)), intT, unitT, intT, (.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 23)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (0, [])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd])) 7)),
    (.declare 4 8),
    (.eval (.atom (.move (0, []))) (.store (.Owner (4, [])) 9)),
    (.eval (.call 2 [(.lend (.Owner (4, [])))]) (.test 10 15)),
    (.openRegion .block 11),
    (.declare 1 12),
    (.eval (.atom (.move (4, [.Snd, .Snd]))) (.store (.Owner (1, [])) 13)),
    (.perform (.watch 2 (1, []) []) 14),
    (.fallTo 18),
    (.openRegion .block 16),
    (.perform (.watch 2 (3, []) []) 17)] ++
    [
    (.fallTo 18),
    (.perform (.touch 2) 19),
    (.perform (.last 2) 20),
    (.perform (.last 2) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgMatchViewBad.evidence = [
    [
    row 1 [(.record off (.record hole off)), off, hole, off, (.record off (.record hole off))] [],
    row 2 [(.record off (.record hole off)), off, hole, off, (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole off)), off, hole, off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [(.record off (.record hole off)), off, hole, onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [(.record off (.record hole off)), off, hole, onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [(.record onBit (.record (.unit true) onBit)), off, hole, onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [(.record onBit (.record (.unit true) onBit)), off, hole, onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 8 [(.record onBit (.record (.unit true) onBit)), off, hole, onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 9 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 10 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 15 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 11 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 16 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 12 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 17 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 13 [(.record off (.record hole off)), onBit, hole, onBit, (.record onBit (.record (.unit true) off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 18 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 14 [(.record off (.record hole off)), onBit, hole, onBit, (.record onBit (.record (.unit true) off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 19 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 20 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 21 [(.record off (.record hole off)), off, hole, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 22 [] []],
    [
    row 23 [(.record off (.record hole off))] []]] := by rfl

theorem request_eq : request OgMatchViewBad.ifc OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.main_rows
    OgMatchViewBad.start OgMatchViewBad.result OgMatchViewBad.after := rfl

theorem verdict_type : validate11 OgMatchViewBad.g OgMatchViewBad.ifc OgMatchViewBad.own OgMatchViewBad.ph
    OgMatchViewBad.evidence 0 OgMatchViewBad.start OgMatchViewBad.main_rows OgMatchViewBad.result OgMatchViewBad.after = false :=
  OgMatchViewBad.verdict

end Core0.OgMatchViewBad.Contracts

namespace Core0.OgMethodView.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgMethodView.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, (.record intT intT))] (.view .Shared intT (.default true)) []), 11)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (3 : Int)) (.int (4 : Int))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.bindView 7)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 8),
    (.endChild 9),
    (.fallTo 10),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 12),
    (.returnView 1 [.Snd])])
    [none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgMethodView.evidence = [
    [
    row 1 [(.record off off), (.record off off)] [],
    row 2 [(.record off off), (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 6 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 9 [(.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 11 [(.record off off), (.record off off)] [],
    row 12 [(.record off off), (.record off off)] [((.lOpen .block), [])]]] := by rfl

theorem request_eq : request OgMethodView.ifc OgMethodView.own OgMethodView.ph OgMethodView.main_rows
    OgMethodView.start OgMethodView.result OgMethodView.after := rfl

theorem verdict_type : validate11 OgMethodView.g OgMethodView.ifc OgMethodView.own OgMethodView.ph
    OgMethodView.evidence 0 OgMethodView.start OgMethodView.main_rows OgMethodView.result OgMethodView.after = false :=
  OgMethodView.verdict

end Core0.OgMethodView.Contracts
