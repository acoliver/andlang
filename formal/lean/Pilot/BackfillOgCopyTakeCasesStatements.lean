import Pilot.BackfillOgCopyTakeCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgCopyTake.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyTake.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record (.record intT (.record intT intT)) unitT))))] (.owned (.record intT (.record intT (.record (.record intT (.record intT intT)) unitT)))) [intT, intT, (.record intT intT), (.record intT (.record intT (.record (.record intT (.record intT intT)) unitT)))]), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) [intT]), 24),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), intT, intT, (.record intT (.record intT (.record (.record intT (.record intT intT)) unitT))), (.record intT (.record intT (.record (.record intT (.record intT intT)) unitT))), (.record intT intT), intT, (.record intT intT), (.record intT intT), (.record intT intT), (.record intT intT)]), 28),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record (.record intT (.record intT intT)) unitT))))] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 72),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 73),
    ((OgSpec.descriptor [] (.owned intT) []), 74),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 75),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 76)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 10)),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.unit ())))))) (.store (.Owner (4, [])) 8)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [.Snd, .Fst])) 9)),
    (.fallTo 23),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 11 20)),
    (.openRegion .block 12),
    (.declare 2 13),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (2, [])) 14)),
    (.declare 3 15),
    (.eval (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Fst, .Snd]))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.unit ())))))) (.store (.Owner (4, [])) 17))] ++
    [
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Fst])) 18)),
    (.eval (.call 4 [(.lend (.Owner (3, [])))]) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Snd])) 19)),
    (.fallTo 23),
    (.openRegion .block 21),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.unit ())))))) (.store (.Owner (4, [])) 22)),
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
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (4 : Int))))) (.store (.Owner (1, [])) 33)),
    (.declare 8 34)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (8, [])) 35)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (8, [.Fst])) 36)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (8, [.Snd])) 37)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeMove (8, []))]) (.ignore 38)),
    (.declare 2 39),
    (.declare 9 40),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (9, [])) 41)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (9, [.Fst])) 42)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (9, [.Snd])) 43)),
    (.eval (.call 1 [(.takeMove (9, []))]) (.store (.Owner (2, [])) 44)),
    (.declare 3 45),
    (.declare 10 46),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (10, [])) 47)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 48),
    (.eval (.call 1 [(.takeMove (10, []))]) (.store (.Owner (3, [])) 49)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (2, [])) 50)),
    (.declare 4 51)] ++
    [
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.unit ())))))) (.store (.Owner (4, [])) 52)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Fst])) 53)),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [.Snd, .Snd, .Fst, .Snd])) 54)),
    (.declare 5 55),
    (.eval (.call 0 [(.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 56)),
    (.eval (.call 3 [(.lend (.Owner (5, [])))]) (.test 57 68)),
    (.openRegion .block 58),
    (.declare 6 59),
    (.eval (.call 4 [(.lend (.Owner (5, [.Snd, .Snd, .Fst, .Snd])))]) (.store (.Owner (6, [])) 60)),
    (.declare 7 61),
    (.declare 11 62),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (11, [])) 63)),
    (.eval (.atom (.copyInt (.Owner (6, [.Fst])))) (.store (.Owner (11, [.Fst])) 64)),
    (.eval (.atom (.copyInt (.Owner (6, [.Snd])))) (.store (.Owner (11, [.Snd])) 65)),
    (.eval (.call 1 [(.takeMove (11, []))]) (.store (.Owner (7, [])) 66)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (2, [])) 67)),
    (.fallTo 68)] ++
    [
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 69),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.ignore 70)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyTake.evidence = [
    [
    row 1 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [],
    row 2 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [])],
    row 3 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 4)])],
    row 10 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 11 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 4)])],
    row 20 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 4)])],
    row 6 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 12 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 21 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 7 [(.record off (.record off (.record (.record off (.record off off)) hole))), onBit, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 13 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 22 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 8 [(.record off (.record off (.record (.record off (.record off off)) hole))), onBit, off, (.record off off), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 14 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, onBit, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 23 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, off, (.record off off), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))))] [((.lOpen .block), [(.retireLocal 4)])],
    row 9 [(.record off (.record off (.record (.record off (.record off off)) hole))), onBit, off, (.record off off), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 15 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, onBit, (.record off off), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 16 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, onBit, (.record onBit onBit), (.record off (.record off (.record (.record off (.record off off)) hole)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 17 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, onBit, (.record onBit onBit), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 18 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, onBit, (.record onBit onBit), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 19 [(.record off (.record off (.record (.record off (.record off off)) hole))), off, onBit, (.record onBit onBit), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]],
    [
    row 24 [(.record onBit onBit), off] [],
    row 25 [(.record onBit onBit), off] [((.lOpen .block), [])],
    row 26 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 27 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 28 [off, (.record off off), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [],
    row 29 [off, (.record off off), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 30 [off, (.record off off), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 31 [onBit, (.record off off), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [onBit, (.record off off), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record onBit onBit), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record onBit onBit), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record onBit onBit), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 38 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, (.record onBit onBit), off, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, (.record onBit onBit), onBit, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, (.record onBit onBit), onBit, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, (.record onBit onBit), onBit, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [onBit, (.record onBit onBit), onBit, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 48 [onBit, (.record onBit onBit), onBit, off, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, (.record onBit onBit), onBit, onBit, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, (.record onBit onBit), onBit, onBit, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, (.record onBit onBit), onBit, onBit, (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off (.record off (.record (.record off (.record off off)) hole))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 68 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record off off), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), off, (.record off off), (.record off off), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), off, (.record off off), (.record off off), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 65 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), off, (.record off off), (.record off off), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), onBit, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true)))), (.record onBit onBit), onBit, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 8), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 71 [(.record off (.record off (.record (.record off (.record off off)) hole)))] []],
    [
    row 72 [(.record off off)] []],
    [
    row 73 [off, off] []],
    [
    row 74 [] []],
    [
    row 75 [off, (.record onBit onBit)] []],
    [
    row 76 [off] []]] := by rfl

theorem request_eq : request OgCopyTake.ifc OgCopyTake.own OgCopyTake.ph OgCopyTake.main_rows
    OgCopyTake.start OgCopyTake.result OgCopyTake.after := rfl

theorem verdict_type : validate11 OgCopyTake.g OgCopyTake.ifc OgCopyTake.own OgCopyTake.ph
    OgCopyTake.evidence 0 OgCopyTake.start OgCopyTake.main_rows OgCopyTake.result OgCopyTake.after = true :=
  OgCopyTake.verdict

end Core0.OgCopyTake.Contracts

namespace Core0.OgCopyTakeBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyTakeBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), unitT, intT, (.record intT intT)]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 27)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Owner (0, [.Snd]))), (.lend (.Owner (0, [.Fst])))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (4 : Int))))) (.store (.Owner (0, [])) 8)),
    (.perform (.watchMut 3 (0, []) []) 9),
    (.declare 2 10),
    (.declare 3 11),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 12)),
    (.eval (.atom (.copyInt (.Owner (0, [.Fst])))) (.store (.Owner (3, [.Fst])) 13)),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (3, [.Snd])) 14)),
    (.eval (.call 0 [(.takeMove (3, []))]) (.store (.Owner (2, [])) 15)),
    (.perform (.lastMut 3) 16),
    (.openRegion .block 17)] ++
    [
    (.openRegion .block 18),
    (.eval (.call 3 [(.lend (.Owner (0, [.Snd]))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (0, [.Snd])) 19)),
    (.fallTo 20),
    (.fallTo 21),
    (.perform (.watchMut 3 (0, []) []) 22),
    (.perform (.lastMut 3) 23),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 24),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyTakeBad.evidence = [
    [
    row 1 [(.record onBit onBit), off] [],
    row 2 [(.record onBit onBit), off] [((.lOpen .block), [])],
    row 3 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off off), hole, off, (.record off off)] [],
    row 6 [(.record off off), hole, off, (.record off off)] [((.lOpen .block), [])],
    row 7 [(.record off off), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit onBit), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit onBit), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 10 [(.record onBit onBit), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 11 [(.record onBit onBit), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 12 [(.record onBit onBit), hole, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 26 [off, off] []],
    [
    row 27 [off, onBit] []]] := by rfl

theorem request_eq : request OgCopyTakeBad.ifc OgCopyTakeBad.own OgCopyTakeBad.ph OgCopyTakeBad.main_rows
    OgCopyTakeBad.start OgCopyTakeBad.result OgCopyTakeBad.after := rfl

theorem verdict_type : validate11 OgCopyTakeBad.g OgCopyTakeBad.ifc OgCopyTakeBad.own OgCopyTakeBad.ph
    OgCopyTakeBad.evidence 0 OgCopyTakeBad.start OgCopyTakeBad.main_rows OgCopyTakeBad.result OgCopyTakeBad.after = false :=
  OgCopyTakeBad.verdict

end Core0.OgCopyTakeBad.Contracts

namespace Core0.OgCopyUnitBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyUnitBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, unitT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [unitT, unitT, intT, unitT]), 3),
    ((OgSpec.descriptor [(.byBorrow, unitT)] (.owned unitT) []), 22)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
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
    (.fallTo 17)] ++
    [
    (.fallTo 18),
    (.perform (.watchMut 3 (0, []) []) 19),
    (.perform (.lastMut 3) 20),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyUnitBad.evidence = [
    [
    row 1 [(.unit true)] [],
    row 2 [(.unit true)] [((.lOpen .block), [])]],
    [
    row 3 [hole, hole, off, hole] [],
    row 4 [hole, hole, off, hole] [((.lOpen .block), [])],
    row 5 [hole, hole, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.unit true), hole, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.unit true), hole, off, hole] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 8 [(.unit true), hole, off, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 9 [(.unit true), hole, off, hole] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 10 [(.unit true), hole, off, (.unit true)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 22 [hole] []]] := by rfl

theorem request_eq : request OgCopyUnitBad.ifc OgCopyUnitBad.own OgCopyUnitBad.ph OgCopyUnitBad.main_rows
    OgCopyUnitBad.start OgCopyUnitBad.result OgCopyUnitBad.after := rfl

theorem verdict_type : validate11 OgCopyUnitBad.g OgCopyUnitBad.ifc OgCopyUnitBad.own OgCopyUnitBad.ph
    OgCopyUnitBad.evidence 0 OgCopyUnitBad.start OgCopyUnitBad.main_rows OgCopyUnitBad.result OgCopyUnitBad.after = false :=
  OgCopyUnitBad.verdict

end Core0.OgCopyUnitBad.Contracts

namespace Core0.OgCopyUnits.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyUnits.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record unitT unitT), unitT, (.record unitT unitT)]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record unitT unitT))] (.owned (.record unitT unitT)) []), 16)]
    ([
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
    (.eval (.atom (.lit (.record (.unit ()) (.unit ())))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyUnits.evidence = [
    [
    row 1 [(.record hole hole), hole, (.record hole hole)] [],
    row 2 [(.record hole hole), hole, (.record hole hole)] [((.lOpen .block), [])],
    row 3 [(.record hole hole), hole, (.record hole hole)] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record (.unit true) (.unit true)), hole, (.record hole hole)] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record (.unit true) (.unit true)), hole, (.record hole hole)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 6 [(.record (.unit true) (.unit true)), hole, (.record hole hole)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 16 [(.record hole hole)] []]] := by rfl

theorem request_eq : request OgCopyUnits.ifc OgCopyUnits.own OgCopyUnits.ph OgCopyUnits.main_rows
    OgCopyUnits.start OgCopyUnits.result OgCopyUnits.after := rfl

theorem verdict_type : validate11 OgCopyUnits.g OgCopyUnits.ifc OgCopyUnits.own OgCopyUnits.ph
    OgCopyUnits.evidence 0 OgCopyUnits.start OgCopyUnits.main_rows OgCopyUnits.result OgCopyUnits.after = false :=
  OgCopyUnits.verdict

end Core0.OgCopyUnits.Contracts

namespace Core0.OgCopyViewBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyViewBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT), (.byTake, intT)] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 3),
    ((OgSpec.descriptor [] (.owned intT) []), 14),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 15)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.returnView 1 []),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 8)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (42 : Int)))]) (.ignore 9)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.takeMove (1, []))]) (.bindView 10)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 11),
    (.endChild 12),
    (.fallTo 13),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyViewBad.evidence = [
    [
    row 1 [off, off, onBit] [],
    row 2 [off, off, onBit] [((.lOpen .block), [])]],
    [
    row 3 [off, off] [],
    row 4 [off, off] [((.lOpen .block), [])],
    row 5 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 14 [] []],
    [
    row 15 [off, onBit] []]] := by rfl

theorem request_eq : request OgCopyViewBad.ifc OgCopyViewBad.own OgCopyViewBad.ph OgCopyViewBad.main_rows
    OgCopyViewBad.start OgCopyViewBad.result OgCopyViewBad.after := rfl

theorem verdict_type : validate11 OgCopyViewBad.g OgCopyViewBad.ifc OgCopyViewBad.own OgCopyViewBad.ph
    OgCopyViewBad.evidence 0 OgCopyViewBad.start OgCopyViewBad.main_rows OgCopyViewBad.result OgCopyViewBad.after = false :=
  OgCopyViewBad.verdict

end Core0.OgCopyViewBad.Contracts

namespace Core0.OgDeferWriteBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgDeferWriteBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, (.record intT intT), intT, intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 30),
    ((OgSpec.descriptor [] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 38),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 39),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 40)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int))))]) (.ignore 7)),
    (.declare 3 8),
    (.perform (.inspect (.copyInt (.Via 0 []))) 9),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.test 10 17)),
    (.openRegion .block 11),
    (.eval (.call 0 [(.takeMove (1, []))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 14)),
    (.fallTo 15),
    (.fallTo 29),
    (.fallTo 17)] ++
    [
    (.openRegion .block 18),
    (.declare 4 19),
    (.openRegion .block 20),
    (.defer [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4 : Int))))] 21),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (4, [])) 22)),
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
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [])) 34))] ++
    [
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 35)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 36),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgDeferWriteBad.evidence = [
    [
    row 1 [onBit] [],
    row 2 [onBit] [((.lOpen .block), [])]],
    [
    row 3 [off, off, (.record off off), off, off] [],
    row 4 [off, off, (.record off off), off, off] [((.lOpen .block), [])],
    row 5 [off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 9 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 10 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 17 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 11 [off, onBit, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 18 [off, onBit, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 12 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 16 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 19 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 13 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 17 [off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 20 [off, onBit, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 14 [off, off, (.record off off), onBit, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 18 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 21 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4 : Int))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 15 [off, off, (.record off off), onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 19 [off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 22 [off, onBit, (.record off off), off, onBit] [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4 : Int))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 29 [off, off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 20 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 23 [off, onBit, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 21 [off, off, (.record off off), off, off] [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4 : Int))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 24 [off, onBit, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 22 [off, off, (.record off off), off, onBit] [((.lOpen .block), [(.inspect (.copyInt (.Owner (1, [])))), (.assign (.Owner (1, [])) (.lit (.int (4 : Int))))]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 25 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 26 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 27 [off, onBit, (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 28 [off, onBit, (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 29 [off, onBit, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]],
    [
    row 30 [off, off] [],
    row 31 [off, off] [((.lOpen .block), [])],
    row 32 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 33 [off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 36 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 37 [] []],
    [
    row 38 [off, (.record onBit onBit)] []],
    [
    row 39 [off, onBit] []],
    [
    row 40 [off] []]] := by rfl

theorem request_eq : request OgDeferWriteBad.ifc OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.main_rows
    OgDeferWriteBad.start OgDeferWriteBad.result OgDeferWriteBad.after := rfl

theorem verdict_type : validate11 OgDeferWriteBad.g OgDeferWriteBad.ifc OgDeferWriteBad.own OgDeferWriteBad.ph
    OgDeferWriteBad.evidence 0 OgDeferWriteBad.start OgDeferWriteBad.main_rows OgDeferWriteBad.result OgDeferWriteBad.after = false :=
  OgDeferWriteBad.verdict

end Core0.OgDeferWriteBad.Contracts

namespace Core0.OgDestructure.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgDestructure.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) [(.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT, (.record intT intT), (.record intT intT), intT]), 6),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) [intT, intT, intT, intT]), 22),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, intT, (.record intT intT), intT, intT, (.record intT intT)]), 32),
    ((OgSpec.descriptor [(.byTake, intT), (.byBorrow, intT)] (.owned intT) []), 53),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 54),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 55),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 56),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 57),
    ((OgSpec.descriptor [] (.owned intT) []), 58)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeLiteral (.int (0 : Int))), (.lend (.Via 0 []))]) (.store (.Owner (1, [.Fst])) 4)),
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
    (.eval (.atom (.copyInt (.Owner (7, [.Fst])))) (.store (.Owner (4, [])) 17))] ++
    [
    (.declare 5 18),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd])))) (.store (.Owner (5, [])) 19)),
    (.declare 8 20),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (4, []))), (.lend (.Owner (2, [])))])), (.takeExpr (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]))]) (.store (.Owner (8, [])) 21)),
    (.eval (.atom (.move (8, []))) .give),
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
    (.declare 0 34)] ++
    [
    (.eval (.call 9 []) (.store (.Owner (0, [.Fst])) 35)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (0, [.Snd])) 36)),
    (.declare 3 37),
    (.eval (.atom (.move (0, []))) (.store (.Owner (3, [])) 38)),
    (.declare 1 39),
    (.eval (.atom (.move (3, [.Fst]))) (.store (.Owner (1, [])) 40)),
    (.declare 2 41),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd])))) (.store (.Owner (2, [])) 42)),
    (.declare 4 43),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (4, [])) 44)),
    (.declare 5 45),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (5, [])) 46)),
    (.eval (.call 1 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.ignore 47)),
    (.declare 6 48),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 49)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (6, [.Fst])) 50)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [.Snd])) 51))] ++
    [
    (.eval (.call 2 [(.takeMove (6, []))]) (.ignore 52)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgDestructure.evidence = [
    [
    row 1 [off, (.record off off)] [],
    row 2 [off, (.record off off)] [((.lOpen .block), [])],
    row 3 [off, (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record onBit off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, off, off, off, off, off, (.record off off), (.record off off), off] [],
    row 7 [off, off, off, off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 8 [off, off, off, off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6)])],
    row 9 [off, off, off, off, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 6)])],
    row 10 [off, off, off, off, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6)])],
    row 11 [off, off, onBit, off, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6)])],
    row 12 [off, off, onBit, off, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 13 [off, off, onBit, onBit, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 14 [off, off, onBit, onBit, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 15 [off, off, onBit, onBit, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]] ++
    [
    row 16 [off, off, onBit, onBit, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 17 [off, off, onBit, onBit, onBit, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 18 [off, off, onBit, onBit, onBit, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 19 [off, off, onBit, onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 20 [off, off, onBit, onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])],
    row 21 [off, off, onBit, onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6)])]],
    [
    row 22 [(.record onBit onBit), off, off, off, off] [],
    row 23 [(.record onBit onBit), off, off, off, off] [((.lOpen .block), [])],
    row 24 [(.record onBit onBit), off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 25 [(.record off onBit), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 26 [(.record off onBit), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 27 [(.record off onBit), onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 28 [(.record off onBit), onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 29 [(.record off onBit), onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 30 [(.record off onBit), onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 31 [(.record off onBit), onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 32 [(.record off off), off, off, (.record off off), off, off, (.record off off)] [],
    row 33 [(.record off off), off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [])],
    row 34 [(.record off off), off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 35 [(.record onBit off), off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 36 [(.record onBit onBit), off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 37 [(.record onBit onBit), off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 38 [(.record off off), off, off, (.record onBit onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 39 [(.record off off), off, off, (.record onBit onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 40 [(.record off off), onBit, off, (.record off onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 41 [(.record off off), onBit, off, (.record off onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]] ++
    [
    row 42 [(.record off off), onBit, onBit, (.record off onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 43 [(.record off off), onBit, onBit, (.record off onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 44 [(.record off off), onBit, onBit, (.record off onBit), onBit, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 45 [(.record off off), onBit, onBit, (.record off onBit), onBit, off, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 46 [(.record off off), onBit, onBit, (.record off onBit), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 47 [(.record off off), onBit, onBit, (.record off onBit), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 48 [(.record off off), onBit, onBit, (.record off onBit), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 49 [(.record off off), onBit, onBit, (.record off onBit), onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 50 [(.record off off), off, onBit, (.record off onBit), onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])],
    row 51 [(.record off off), off, onBit, (.record off onBit), onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]] ++
    [
    row 52 [(.record off off), off, onBit, (.record off onBit), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3), (.retireLocal 0)])]],
    [
    row 53 [onBit, off] []],
    [
    row 54 [off, off] []],
    [
    row 55 [onBit, onBit] []],
    [
    row 56 [off] []],
    [
    row 57 [onBit] []],
    [
    row 58 [] []]] := by rfl

theorem request_eq : request OgDestructure.ifc OgDestructure.own OgDestructure.ph OgDestructure.main_rows
    OgDestructure.start OgDestructure.result OgDestructure.after := rfl

theorem verdict_type : validate11 OgDestructure.g OgDestructure.ifc OgDestructure.own OgDestructure.ph
    OgDestructure.evidence 0 OgDestructure.start OgDestructure.main_rows OgDestructure.result OgDestructure.after = true :=
  OgDestructure.verdict

end Core0.OgDestructure.Contracts

namespace Core0.OgDestructureBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgDestructureBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), unitT, intT, intT, intT, (.record intT intT)]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 20)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 4)),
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
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 17)] ++
    [
    (.perform (.last 1) 18),
    (.perform (.last 1) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgDestructureBad.evidence = [
    [
    row 1 [(.record off off), hole, off, off, off, (.record off off)] [],
    row 2 [(.record off off), hole, off, off, off, (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), hole, off, off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [(.record off off), hole, off, off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [(.record off off), hole, off, off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 6 [(.record onBit off), hole, off, off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 7 [(.record onBit onBit), hole, off, off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 8 [(.record onBit onBit), hole, off, off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []),
    row 9 [(.record onBit onBit), hole, off, off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), [])],
    [
    row 20 [] []]] := by rfl

theorem request_eq : request OgDestructureBad.ifc OgDestructureBad.own OgDestructureBad.ph OgDestructureBad.main_rows
    OgDestructureBad.start OgDestructureBad.result OgDestructureBad.after := rfl

theorem verdict_type : validate11 OgDestructureBad.g OgDestructureBad.ifc OgDestructureBad.own OgDestructureBad.ph
    OgDestructureBad.evidence 0 OgDestructureBad.start OgDestructureBad.main_rows OgDestructureBad.result OgDestructureBad.after = false :=
  OgDestructureBad.verdict

end Core0.OgDestructureBad.Contracts

namespace Core0.OgElementArg.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementArg.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT)] (.owned unitT) []), 5),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, (.record intT intT), intT]), 8),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, (.record intT intT), (.record intT intT), intT]), 26),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 50),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 51),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 52),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 53),
    ((OgSpec.descriptor [] (.owned intT) []), 54),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 55),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 56)]
    ([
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
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 11)),
    (.declare 1 12),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 13)),
    (.declare 2 14),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 15)),
    (.declare 4 16),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 17))] ++
    [
    (.openRegion (.iter 17 17) 18),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 19 24)),
    (.openRegion .block 20),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeExpr (.call 0 [(.lend (.Owner (3, [])))]))]) (.store (.Owner (1, [])) 21)),
    (.fallTo 22),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 23)),
    .continueLoop,
    (.fallTo 25),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 27),
    (.declare 0 28),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 29)),
    (.declare 3 30),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 31)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [.Fst])) 32)),
    (.eval (.call 8 []) (.store (.Owner (3, [.Snd])) 33)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 34))] ++
    [
    (.declare 4 35),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 36)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (4, [.Fst])) 37)),
    (.eval (.call 8 []) (.store (.Owner (4, [.Snd])) 38)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 39)),
    (.declare 5 40),
    (.eval (.atom (.lit (.int (10 : Int)))) (.store (.Owner (5, [])) 41)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 42)),
    (.declare 1 43),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 44)),
    (.declare 2 45),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 46)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 47)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 48),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 49),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementArg.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off off), off] [],
    row 6 [(.record off off), off] [((.lOpen .block), [])],
    row 7 [(.record off off), off] [((.lOpen .block), [])]],
    [
    row 8 [off, off, off, (.record off off), off] [],
    row 9 [off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 10 [off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 11 [off, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [off, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 13 [off, onBit, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 14 [off, onBit, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 15 [off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 16 [off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 17 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 18 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 19 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 24 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 20 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 25 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 21 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 22 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 23 [off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]],
    [
    row 26 [off, off, off, (.record off off), (.record off off), off] [],
    row 27 [off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 28 [off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 31 [onBit, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 32 [onBit, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 33 [onBit, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 34 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 35 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]] ++
    [
    row 36 [onBit, off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 37 [onBit, off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 38 [onBit, off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 39 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 40 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 41 [onBit, off, off, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 42 [onBit, off, off, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 43 [onBit, off, off, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 44 [onBit, onBit, off, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 45 [onBit, onBit, off, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]] ++
    [
    row 46 [onBit, onBit, onBit, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 47 [onBit, onBit, onBit, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 48 [onBit, onBit, onBit, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 49 [onBit, onBit, onBit, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]],
    [
    row 50 [off] []],
    [
    row 51 [onBit] []],
    [
    row 52 [off, onBit] []],
    [
    row 53 [off, off] []],
    [
    row 54 [] []],
    [
    row 55 [off, (.record onBit onBit)] []],
    [
    row 56 [off, off] []]] := by rfl

theorem request_eq : request OgElementArg.ifc OgElementArg.own OgElementArg.ph OgElementArg.main_rows
    OgElementArg.start OgElementArg.result OgElementArg.after := rfl

theorem verdict_type : validate11 OgElementArg.g OgElementArg.ifc OgElementArg.own OgElementArg.ph
    OgElementArg.evidence 0 OgElementArg.start OgElementArg.main_rows OgElementArg.result OgElementArg.after = true :=
  OgElementArg.verdict

end Core0.OgElementArg.Contracts

namespace Core0.OgElementArgBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementArgBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT)] (.owned unitT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, (.record intT intT), intT]), 4),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 22),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 24),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 25)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 []))]) (.store (.Via 0 [.Fst]) 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 7)),
    (.declare 0 8),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 9)),
    (.declare 3 10),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 11)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [.Fst])) 12)),
    (.eval (.call 3 []) (.store (.Owner (3, [.Snd])) 13)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 14)),
    (.perform (.watch 1 (0, []) []) 15),
    (.declare 4 16),
    (.eval (.atom (.lit (.int (10 : Int)))) (.store (.Owner (4, [])) 17))] ++
    [
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.ignore 18)),
    (.perform (.touch 1) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementArgBad.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [])]],
    [
    row 4 [off, hole, off, (.record off off), off] [],
    row 5 [off, hole, off, (.record off off), off] [((.lOpen .block), [])],
    row 6 [off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 7 [off, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [off, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 9 [onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 10 [onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 11 [onBit, hole, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 12 [onBit, hole, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 13 [onBit, hole, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]] ++
    [
    row 14 [onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 15 [onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 22 [off, off] []],
    [
    row 23 [] []],
    [
    row 24 [off, (.record onBit onBit)] []],
    [
    row 25 [off, off] []]] := by rfl

theorem request_eq : request OgElementArgBad.ifc OgElementArgBad.own OgElementArgBad.ph OgElementArgBad.main_rows
    OgElementArgBad.start OgElementArgBad.result OgElementArgBad.after := rfl

theorem verdict_type : validate11 OgElementArgBad.g OgElementArgBad.ifc OgElementArgBad.own OgElementArgBad.ph
    OgElementArgBad.evidence 0 OgElementArgBad.start OgElementArgBad.main_rows OgElementArgBad.result OgElementArgBad.after = false :=
  OgElementArgBad.verdict

end Core0.OgElementArgBad.Contracts
