import Pilot.BackfillOgNestedPatCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgNestedPat.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgNestedPat.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))))] (.owned intT) [intT, unitT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))))] (.owned intT) [intT, intT]), 33),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))))))] (.owned intT) [intT]), 46),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))), (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))), (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))), (.record intT (.record unitT (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT)))))]), 53),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))))] (.owned intT) []), 70),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 72),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 73),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT (.record (.record intT (.record intT (.record intT intT))) (.record (.record intT (.record intT (.record intT (.record intT intT)))) unitT))))))] (.owned intT) []), 74),
    ((OgSpec.descriptor [] (.owned intT) []), 75)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 5 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 6)),
    (.fallTo 32),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 8 13)),
    (.openRegion .block 9),
    (.declare 1 10),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst, .Snd, .Fst]))) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (5, [])) 12)),
    (.fallTo 32),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 14 17)),
    (.openRegion .block 15),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Fst, .Snd, .Snd, .Fst]))]))]) (.store (.Owner (5, [])) 16)),
    (.fallTo 32)] ++
    [
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 18 23)),
    (.openRegion .block 19),
    (.declare 3 20),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (3, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (5, [])) 22)),
    (.fallTo 32),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 24 29)),
    (.openRegion .block 25),
    (.declare 4 26),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (4, [])) 27)),
    (.eval (.call 7 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [])) 28)),
    (.fallTo 32),
    (.openRegion .block 30),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (5, [])) 31)),
    (.fallTo 32),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 34)] ++
    [
    (.declare 2 35),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 36 42)),
    (.openRegion .block 37),
    (.declare 1 38),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst, .Snd, .Fst]))) (.store (.Owner (1, [])) 39)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst, .Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 40)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 41)),
    (.fallTo 45),
    (.openRegion .block 43),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 44)),
    (.fallTo 45),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 47),
    (.eval (.call 8 [(.lend (.Via 0 []))]) (.test 48 52)),
    (.openRegion .block 49),
    (.declare 1 50),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Snd, .Fst]))) (.store (.Owner (1, [])) 51))] ++
    [
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (4 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.unit ())))))) (.store (.Owner (0, [])) 56)),
    (.declare 1 57),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.unit ())))))) (.store (.Owner (1, [])) 58)),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (1, [.Snd, .Fst])) 59)),
    (.eval (.call 9 []) (.store (.Owner (1, [.Snd, .Fst, .Snd, .Snd, .Fst])) 60)),
    (.declare 2 61),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))) (.record (.record (.int (5 : Int)) (.record (.int (0 : Int)) (.record (.int (2 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.unit ())))))) (.store (.Owner (2, [])) 62)),
    (.declare 3 63),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (9 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.unit ())))))))) (.store (.Owner (3, [])) 64)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 65)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 66)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.ignore 67)),
    (.eval (.call 2 [(.lend (.Owner (3, [])))]) (.ignore 68))] ++
    [
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.ignore 69)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgNestedPat.evidence = [
    [
    row 1 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [],
    row 2 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 4 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 7 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 5 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])],
    row 8 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 13 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 6 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])],
    row 9 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]] ++
    [
    row 14 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 17 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 32 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, onBit] [((.lOpen .block), [(.retireLocal 5)])],
    row 10 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5)])],
    row 15 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])],
    row 18 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 23 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 11 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), onBit, hole, off, off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5)])],
    row 16 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])],
    row 19 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])]] ++
    [
    row 24 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 29 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 12 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), onBit, hole, off, off, onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5)])],
    row 20 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 5)])],
    row 25 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])],
    row 30 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])],
    row 21 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 5)])],
    row 26 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5)])],
    row 31 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)])],
    row 22 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 5)])]] ++
    [
    row 27 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5)])],
    row 28 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, hole, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5)])]],
    [
    row 33 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [],
    row 34 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [((.lOpen .block), [])],
    row 35 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 36 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 42 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 37 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 43 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 38 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 44 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 39 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 45 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 40 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 41 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), onBit, onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 46 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))))), off] [],
    row 47 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))))), off] [((.lOpen .block), [])],
    row 48 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))))), off] [((.lOpen .block), [])],
    row 52 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))))), off] [((.lOpen .block), [])],
    row 49 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))))), off] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 50 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))))), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 51 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))))), onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 53 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [],
    row 54 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [])],
    row 55 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 57 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 58 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 59 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 60 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 61 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 63 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.unit true) (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true))))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.unit true) (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true))))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.unit true) (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true))))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.unit true) (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true))))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.unit true) (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true))))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [(.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true)))), (.record onBit (.record (.unit true) (.record onBit (.record (.record onBit (.record onBit (.record onBit onBit))) (.record (.record onBit (.record onBit (.record onBit (.record onBit onBit)))) (.unit true))))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 70 [(.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))] []],
    [
    row 71 [off] []],
    [
    row 72 [onBit] []],
    [
    row 73 [off, onBit] []],
    [
    row 74 [(.record off (.record hole (.record off (.record (.record off (.record off (.record off off))) (.record (.record off (.record off (.record off (.record off off)))) hole)))))] []],
    [
    row 75 [] []]] := by rfl

theorem request_eq : request OgNestedPat.ifc OgNestedPat.own OgNestedPat.ph OgNestedPat.main_rows
    OgNestedPat.start OgNestedPat.result OgNestedPat.after := rfl

theorem verdict_type : validate11 OgNestedPat.g OgNestedPat.ifc OgNestedPat.own OgNestedPat.ph
    OgNestedPat.evidence 0 OgNestedPat.start OgNestedPat.main_rows OgNestedPat.result OgNestedPat.after = true :=
  OgNestedPat.verdict

end Core0.OgNestedPat.Contracts

namespace Core0.OgNestedPatBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgNestedPatBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [(.record intT (.record (.record intT (.record intT intT)) unitT)), intT, unitT, (.record intT (.record (.record intT (.record intT intT)) unitT)), intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 34),
    ((OgSpec.descriptor [] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 36),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT (.record intT intT)) unitT)))] (.owned intT) []), 39)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.unit ()))))) (.store (.Owner (1, [])) 4)),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 5 15)),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 3 []) (.store (.Owner (2, [])) 8)),
    (.eval (.call 4 [(.lend (.Owner (2, [])))]) (.ignore 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.unit ()))))) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (4, [.Snd, .Fst])) 12)),
    (.eval (.atom (.move (2, []))) (.store (.Owner (4, [.Snd, .Fst, .Snd, .Snd])) 13)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 14)),
    (.fallTo 15),
    (.declare 5 16),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.test 17 24))] ++
    [
    (.openRegion .block 18),
    (.perform (.watch 4 (1, [.Snd, .Fst, .Snd, .Snd]) []) 19),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.unit ()))))) (.store (.Owner (1, [])) 20)),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (1, [.Snd, .Fst, .Snd, .Snd])))]))]) (.store (.Owner (5, [])) 21)),
    (.perform (.last 4) 22),
    (.perform (.last 4) 23),
    (.fallTo 27),
    (.openRegion .block 25),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 26)),
    (.fallTo 27),
    (.perform (.last 4) 28),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 32)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 33)),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgNestedPatBad.evidence = [
    [
    row 1 [off, (.record off (.record (.record off (.record off off)) hole)), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [],
    row 2 [off, (.record off (.record (.record off (.record off off)) hole)), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record (.record off (.record off off)) hole)), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 15 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 16 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 7 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 17 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]] ++
    [
    row 24 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 8 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), onBit, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 25 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 9 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), onBit, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 19 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(4, (.loan (.loc (1, [.Snd, .Fst, .Snd, .Snd]))))], [(4, [])]), []),
    row 26 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 10 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), onBit, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 27 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 11 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), onBit, hole, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 28 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 12 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), onBit, hole, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 13 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 14 [off, (.record onBit (.record (.record onBit (.record onBit onBit)) (.unit true))), off, hole, (.record off (.record (.record off (.record off off)) hole)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 29 [off] [],
    row 30 [off] [((.lOpen .block), [])],
    row 31 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 33 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 34 [off, onBit] []],
    [
    row 35 [] []],
    [
    row 36 [off] []],
    [
    row 37 [off] []],
    [
    row 38 [onBit] []],
    [
    row 39 [(.record off (.record (.record off (.record off off)) hole))] []]] := by rfl

theorem request_eq : request OgNestedPatBad.ifc OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.main_rows
    OgNestedPatBad.start OgNestedPatBad.result OgNestedPatBad.after := rfl

theorem verdict_type : validate11 OgNestedPatBad.g OgNestedPatBad.ifc OgNestedPatBad.own OgNestedPatBad.ph
    OgNestedPatBad.evidence 0 OgNestedPatBad.start OgNestedPatBad.main_rows OgNestedPatBad.result OgNestedPatBad.after = false :=
  OgNestedPatBad.verdict

end Core0.OgNestedPatBad.Contracts

namespace Core0.OgNever.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgNever.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned unitT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT]), 15),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 32),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 40)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.perform (.inspect (.copyInt (.Via 0 []))) 4),
    (.perform .raise 5),
    (.openRegion .block 6),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 7 12)),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 11)),
    (.perform .raise 12),
    (.declare 2 13),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 1 17)] ++
    [
    (.perform (.inspect (.copyInt (.Via 0 []))) 18),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 19 22)),
    (.openRegion .block 20),
    (.eval (.atom (.lit (.int (10 : Int)))) (.store (.Owner (1, [])) 21)),
    (.fallTo 31),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.test 23 26)),
    (.openRegion .block 24),
    (.eval (.atom (.lit (.int (11 : Int)))) (.store (.Owner (1, [])) 25)),
    (.fallTo 31),
    (.openRegion .block 27),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [])) 29)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.ignore 30)),
    (.perform .raise 31),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 33),
    (.declare 0 34)] ++
    [
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (0, [])) 35)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 36)),
    (.declare 1 37),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 38)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.ignore 39)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgNever.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])],
    row 4 [off] [((.lOpen .block), [])]],
    [
    row 5 [off, off, off] [],
    row 6 [off, off, off] [((.lOpen .block), [])],
    row 7 [off, off, off] [((.lOpen .block), [])],
    row 12 [off, off, off] [((.lOpen .block), [])],
    row 8 [off, off, off] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 13 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 14 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 11 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 15 [off, off, off] [],
    row 16 [off, off, off] [((.lOpen .block), [])],
    row 17 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 19 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 22 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 20 [off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 23 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 26 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 21 [off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 24 [off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 27 [off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 31 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 25 [off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 28 [off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 29 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 30 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 32 [off, off] [],
    row 33 [off, off] [((.lOpen .block), [])],
    row 34 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 35 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 36 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 37 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 40 [off, onBit] []]] := by rfl

theorem request_eq : request OgNever.ifc OgNever.own OgNever.ph OgNever.main_rows
    OgNever.start OgNever.result OgNever.after := rfl

theorem verdict_type : validate11 OgNever.g OgNever.ifc OgNever.own OgNever.ph
    OgNever.evidence 0 OgNever.start OgNever.main_rows OgNever.result OgNever.after = true :=
  OgNever.verdict

end Core0.OgNever.Contracts

namespace Core0.OgNeverBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgNeverBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned unitT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 4),
    ((OgSpec.descriptor [] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 24)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.perform .raise 4),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 7)),
    (.declare 0 8),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 9)),
    (.perform (.watch 1 (0, []) []) 10),
    (.perform (.touch 1) 11),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 3 14),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 15)),
    (.eval (.call 0 [(.lend (.Owner (3, [])))]) (.ignore 16)),
    (.perform .raise 17)] ++
    [
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 18)),
    (.perform (.touch 1) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgNeverBad.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off, hole, off, off] [],
    row 5 [off, hole, off, off] [((.lOpen .block), [])],
    row 6 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 7 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 9 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 10 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 11 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 12 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 13 [onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 14 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 22 [] []],
    [
    row 23 [off, off] []],
    [
    row 24 [off] []]] := by rfl

theorem request_eq : request OgNeverBad.ifc OgNeverBad.own OgNeverBad.ph OgNeverBad.main_rows
    OgNeverBad.start OgNeverBad.result OgNeverBad.after := rfl

theorem verdict_type : validate11 OgNeverBad.g OgNeverBad.ifc OgNeverBad.own OgNeverBad.ph
    OgNeverBad.evidence 0 OgNeverBad.start OgNeverBad.main_rows OgNeverBad.result OgNeverBad.after = false :=
  OgNeverBad.verdict

end Core0.OgNeverBad.Contracts
