import Pilot.BackfillOgForMutFieldBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgForMutFieldBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForMutFieldBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT)))] (.owned intT) [intT, unitT, intT, (.record intT (.record intT intT))]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record intT intT))]), 22),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 35)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.borrow .Shared (.Via 0 [.Fst]) 7),
    (.openRegion (.iter 7 7) 8),
    (.eval (.call 2 [(.lend (.Via 1 [.Fst]))]) (.test 9 18)),
    (.openRegion .block 10),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 11)),
    (.declare 4 12),
    (.eval (.call 4 []) (.store (.Owner (4, [.Fst])) 13)),
    (.eval (.call 4 []) (.store (.Owner (4, [.Snd, .Fst])) 14)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [.Snd, .Snd])) 15)),
    (.eval (.atom (.move (4, []))) (.store (.Via 1 []) 16)),
    (.fallTo 17)] ++
    [
    .continueLoop,
    (.fallTo 19),
    (.endChild 20),
    (.fallTo 21),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 23),
    (.declare 0 24),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 25)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3 : Int)))]) (.ignore 26)),
    (.declare 1 27),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Fst])) 28)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Fst])) 29)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [.Snd, .Snd])) 30)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 31)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForMutFieldBad.evidence = [
    [
    row 1 [(.record off (.record off off)), off, hole, off, (.record off (.record off off))] [],
    row 2 [(.record off (.record off off)), off, hole, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off)), off, hole, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [(.record off (.record off off)), off, hole, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [(.record off (.record off off)), off, hole, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 18 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 10 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 19 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 20 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 21 [(.record off (.record off off)), onBit, hole, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 13 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record off off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 14 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 15 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 22 [off, (.record off (.record off off))] [],
    row 23 [off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 24 [off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 26 [onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 27 [onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 28 [off, (.record onBit (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 29 [off, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 30 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 32 [off] []],
    [
    row 33 [off, off] []],
    [
    row 34 [] []],
    [
    row 35 [off, onBit] []]] := by rfl

theorem request_eq : request OgForMutFieldBad.ifc OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.main_rows
    OgForMutFieldBad.start OgForMutFieldBad.result OgForMutFieldBad.after := rfl

theorem verdict_type : validate11 OgForMutFieldBad.g OgForMutFieldBad.ifc OgForMutFieldBad.own OgForMutFieldBad.ph
    OgForMutFieldBad.evidence 0 OgForMutFieldBad.start OgForMutFieldBad.main_rows OgForMutFieldBad.result OgForMutFieldBad.after = false :=
  OgForMutFieldBad.verdict

end Core0.OgForMutFieldBad.Contracts

namespace Core0.OgForMutParam.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForMutParam.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT)))] (.owned intT) [intT, unitT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT), (.byMut, intT), (.byBorrow, intT)] (.owned intT) [intT, unitT, intT, unitT, (.record intT intT), (.record intT intT), intT, (.record intT intT)]), 26),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned intT) [unitT, (.record intT intT)]), 70),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, (.record intT (.record intT intT)), (.record intT intT), (.record intT intT), intT, intT]), 87),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 120),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 121),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 122),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 123),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 124),
    ((OgSpec.descriptor [] (.owned intT) []), 125),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 126)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.borrow .Shared (.Via 0 [.Fst]) 7),
    (.openRegion (.iter 7 7) 8),
    (.eval (.call 4 [(.lend (.Via 1 [.Fst]))]) (.test 9 18)),
    (.openRegion .block 10),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 11)),
    (.eval (.call 6 [(.lend (.Via 1 [.Snd, .Snd])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 1 [.Snd, .Snd]) 12)),
    (.declare 4 13),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 14)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 15)),
    (.eval (.call 7 [(.lend (.Via 1 [.Snd, .Fst])), (.takeMove (4, []))]) (.ignore 16)),
    (.fallTo 17)] ++
    [
    .continueLoop,
    (.fallTo 19),
    (.endChild 20),
    (.fallTo 21),
    (.declare 5 22),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 23)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (5, [])) 24)),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst])), (.takeMove (5, []))]) (.ignore 25)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 27),
    (.declare 7 28),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (7, [])) 29)),
    (.declare 8 30),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (8, [])) 31)),
    (.declare 3 32),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 33)),
    (.borrow .Shared (.Via 0 []) 34)] ++
    [
    (.openRegion (.iter 34 34) 35),
    (.eval (.call 4 [(.lend (.Via 1 []))]) (.test 36 48)),
    (.openRegion .block 37),
    (.eval (.call 6 [(.lend (.Owner (7, [.Snd]))), (.takeLiteral (.int (0 : Int)))]) (.test 38 40)),
    (.openRegion .block 39),
    .continueLoop,
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeExpr (.call 5 [(.lend (.Owner (7, [.Snd]))), (.lend (.Via 3 []))]))]) (.store (.Owner (3, [])) 41)),
    (.declare 9 42),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (9, [])) 43)),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd])))) (.store (.Owner (9, [])) 44)),
    (.eval (.call 7 [(.lend (.Via 2 [])), (.takeMove (9, []))]) (.ignore 45)),
    (.perform (.inspect (.copyInt (.Owner (7, [.Fst])))) 46),
    (.fallTo 47),
    .continueLoop,
    (.fallTo 49),
    (.endChild 50),
    (.fallTo 51)] ++
    [
    (.declare 5 52),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 53)),
    (.borrow .Shared (.Via 0 []) 54),
    (.openRegion (.iter 54 54) 55),
    (.eval (.call 4 [(.lend (.Via 1 []))]) (.test 56 61)),
    (.openRegion .block 57),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeExpr (.call 6 [(.lend (.Owner (8, [.Snd]))), (.takeExpr (.call 4 [(.lend (.Owner (5, [])))]))]))]) (.store (.Owner (3, [])) 58)),
    (.fallTo 59),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [])) 60)),
    .continueLoop,
    (.fallTo 62),
    (.endChild 63),
    (.fallTo 64),
    (.declare 10 65),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (10, [])) 66)),
    (.eval (.call 9 []) (.store (.Owner (10, [.Fst])) 67)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (10, [.Snd])) 68))] ++
    [
    (.eval (.call 8 [(.lend (.Via 0 [])), (.takeMove (10, []))]) (.ignore 69)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) .give),
    (.openRegion .block 71),
    (.declare 3 72),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 73)),
    (.borrow .Shared (.Via 0 []) 74),
    (.openRegion (.iter 74 74) 75),
    (.eval (.call 4 [(.lend (.Via 1 []))]) (.test 76 82)),
    (.openRegion .block 77),
    (.eval (.call 5 [(.lend (.Owner (3, [.Snd]))), (.lend (.Via 2 []))]) (.test 78 80)),
    (.openRegion .block 79),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd])))) .give),
    (.fallTo 81),
    .continueLoop,
    (.fallTo 83),
    (.endChild 84),
    (.fallTo 85)] ++
    [
    (.eval (.call 10 [(.lend (.Via 0 []))]) (.ignore 86)),
    (.eval (.atom (.lit (.int (-1 : Int)))) .give),
    (.openRegion .block 88),
    (.declare 0 89),
    (.eval (.call 9 []) (.store (.Owner (0, [])) 90)),
    (.declare 4 91),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 92)),
    (.eval (.call 9 []) (.store (.Owner (4, [.Fst])) 93)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (4, [.Snd])) 94)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 95)),
    (.declare 5 96),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 97)),
    (.eval (.call 9 []) (.store (.Owner (5, [.Fst])) 98)),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (5, [.Snd])) 99)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 100)),
    (.declare 1 101),
    (.eval (.call 9 []) (.store (.Owner (1, [])) 102))] ++
    [
    (.declare 6 103),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [])) 104)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (6, [])))]) (.ignore 105)),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 106)),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.ignore 107)),
    (.declare 7 108),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (7, [])) 109)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (7, [])))]) (.ignore 110)),
    (.declare 2 111),
    (.eval (.call 9 []) (.store (.Owner (2, [])) 112)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.int (3 : Int)))]) (.ignore 113)),
    (.declare 3 114),
    (.eval (.atom (.move (2, []))) (.store (.Owner (3, [.Fst])) 115)),
    (.eval (.call 9 []) (.store (.Owner (3, [.Snd, .Fst])) 116)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [.Snd, .Snd])) 117)),
    (.eval (.call 0 [(.lend (.Owner (3, [])))]) (.ignore 118)),
    (.perform (.inspect (.copyInt (.Owner (3, [.Snd, .Snd])))) 119)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForMutParam.evidence = [
    [
    row 1 [(.record off (.record off off)), off, hole, off, off, off] [],
    row 2 [(.record off (.record off off)), off, hole, off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off)), off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [(.record off (.record off off)), off, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [(.record off (.record off off)), off, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 18 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 10 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 19 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 20 [(.record off (.record off off)), onBit, hole, onBit, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 21 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 13 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 22 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 3)])],
    row 14 [(.record off (.record off off)), onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 23 [(.record off (.record off off)), onBit, hole, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 15 [(.record off (.record off off)), onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 24 [(.record off (.record off off)), onBit, hole, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 3)])],
    row 16 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 25 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 3)])],
    row 17 [(.record off (.record off off)), onBit, hole, onBit, off, off] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [.Fst])) [(.Shared, (.param 0 [.Fst]))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 26 [off, off, off, off, hole, off, hole, (.record off off), (.record off off), off, (.record off off)] [],
    row 27 [off, off, off, off, hole, off, hole, (.record off off), (.record off off), off, (.record off off)] [((.lOpen .block), [])],
    row 28 [off, off, off, off, hole, off, hole, (.record off off), (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 7)])],
    row 29 [off, off, off, off, hole, off, hole, (.record onBit onBit), (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 7)])],
    row 30 [off, off, off, off, hole, off, hole, (.record onBit onBit), (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)])],
    row 31 [off, off, off, off, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)])],
    row 32 [off, off, off, off, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 33 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 34 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 35 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])]] ++
    [
    row 36 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 48 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 37 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 49 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 38 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 40 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 50 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 39 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 41 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 51 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])]] ++
    [
    row 42 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 52 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 43 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 53 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 44 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 54 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 45 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 55 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 54 54)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 46 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 56 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 54 54)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])]] ++
    [
    row 61 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 54 54)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 47 [off, off, off, onBit, hole, off, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 34 34)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 57 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 54 54)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 62 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 58 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 54 54)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 63 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 59 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 54 54)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 64 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 60 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen (.iter 54 54)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 65 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])]] ++
    [
    row 66 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 67 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 68 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])],
    row 69 [off, off, off, onBit, hole, onBit, hole, (.record onBit onBit), (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 3), (.retireLocal 8), (.retireLocal 7)])]],
    [
    row 70 [off, off, hole, (.record off off)] [],
    row 71 [off, off, hole, (.record off off)] [((.lOpen .block), [])],
    row 72 [off, off, hole, (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 73 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])],
    row 74 [off, off, hole, (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 75 [off, off, hole, (.record onBit onBit)] [((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 76 [off, off, hole, (.record onBit onBit)] [((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 82 [off, off, hole, (.record onBit onBit)] [((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 77 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 83 [off, off, hole, (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])]] ++
    [
    row 78 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 80 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 84 [off, off, hole, (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3)])],
    row 79 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 81 [off, off, hole, (.record onBit onBit)] [((.lOpen (.iter 74 74)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 85 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])],
    row 86 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 87 [off, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [],
    row 88 [off, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [])],
    row 89 [off, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 90 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 91 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 92 [onBit, off, off, (.record off (.record off off)), (.record onBit onBit), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 93 [onBit, off, off, (.record off (.record off off)), (.record onBit onBit), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 94 [onBit, off, off, (.record off (.record off off)), (.record onBit onBit), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 95 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 96 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])]] ++
    [
    row 97 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 98 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 99 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 100 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 101 [onBit, off, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 102 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 103 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 104 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 105 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 106 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])]] ++
    [
    row 107 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 108 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 109 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 110 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 111 [onBit, onBit, off, (.record off (.record off off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 112 [onBit, onBit, onBit, (.record off (.record off off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 113 [onBit, onBit, onBit, (.record off (.record off off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 114 [onBit, onBit, onBit, (.record off (.record off off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 115 [onBit, onBit, off, (.record onBit (.record off off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 116 [onBit, onBit, off, (.record onBit (.record onBit off)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])]] ++
    [
    row 117 [onBit, onBit, off, (.record onBit (.record onBit onBit)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 118 [onBit, onBit, off, (.record onBit (.record onBit onBit)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])],
    row 119 [onBit, onBit, off, (.record onBit (.record onBit onBit)), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 7), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])]],
    [
    row 120 [off] []],
    [
    row 121 [off, off] []],
    [
    row 122 [off, onBit] []],
    [
    row 123 [off, onBit] []],
    [
    row 124 [off, (.record onBit onBit)] []],
    [
    row 125 [] []],
    [
    row 126 [off] []]] := by rfl

theorem request_eq : request OgForMutParam.ifc OgForMutParam.own OgForMutParam.ph OgForMutParam.main_rows
    OgForMutParam.start OgForMutParam.result OgForMutParam.after := rfl

theorem verdict_type : validate11 OgForMutParam.g OgForMutParam.ifc OgForMutParam.own OgForMutParam.ph
    OgForMutParam.evidence 0 OgForMutParam.start OgForMutParam.main_rows OgForMutParam.result OgForMutParam.after = true :=
  OgForMutParam.verdict

end Core0.OgForMutParam.Contracts

namespace Core0.OgForMutParamBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForMutParamBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT, unitT, (.record intT intT), (.record intT intT)]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT)]), 25),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 38),
    ((OgSpec.descriptor [] (.owned intT) []), 39)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.borrow .Shared (.Via 0 []) 7),
    (.openRegion (.iter 7 7) 8),
    (.eval (.call 2 [(.lend (.Via 1 []))]) (.test 9 21)),
    (.openRegion .block 10),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [.Snd])))]) (.store (.Owner (1, [])) 11)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (10 : Int)))]) (.test 12 19)),
    (.openRegion .block 13),
    (.declare 4 14),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 15)),
    (.eval (.call 6 []) (.store (.Owner (4, [.Fst])) 16)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [.Snd])) 17))] ++
    [
    (.eval (.call 5 [(.lend (.Via 1 [])), (.takeMove (4, []))]) (.ignore 18)),
    (.fallTo 19),
    (.fallTo 20),
    .continueLoop,
    (.fallTo 22),
    (.endChild 23),
    (.fallTo 24),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 28)),
    (.declare 1 29),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (1, [])) 30)),
    (.eval (.call 6 []) (.store (.Owner (1, [.Fst])) 31)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Snd])) 32)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 33)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 34))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForMutParamBad.evidence = [
    [
    row 1 [off, off, hole, (.record off off), (.record off off)] [],
    row 2 [off, off, hole, (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 3 [off, off, hole, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 21 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 10 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 22 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 23 [off, onBit, hole, (.record onBit onBit), (.record off off)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 19 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 24 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 13 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 20 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 14 [off, onBit, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 15 [off, onBit, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 16 [off, onBit, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 17 [off, onBit, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 25 [off, (.record off off)] [],
    row 26 [off, (.record off off)] [((.lOpen .block), [])],
    row 27 [off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 30 [onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 35 [off] []],
    [
    row 36 [off, off] []],
    [
    row 37 [off, onBit] []],
    [
    row 38 [off, (.record onBit onBit)] []],
    [
    row 39 [] []]] := by rfl

theorem request_eq : request OgForMutParamBad.ifc OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.main_rows
    OgForMutParamBad.start OgForMutParamBad.result OgForMutParamBad.after := rfl

theorem verdict_type : validate11 OgForMutParamBad.g OgForMutParamBad.ifc OgForMutParamBad.own OgForMutParamBad.ph
    OgForMutParamBad.evidence 0 OgForMutParamBad.start OgForMutParamBad.main_rows OgForMutParamBad.result OgForMutParamBad.after = false :=
  OgForMutParamBad.verdict

end Core0.OgForMutParamBad.Contracts

namespace Core0.OgForTemp.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForTemp.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT]), 9),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT, intT, intT, unitT, intT, intT, unitT, intT, intT, intT, intT]), 22),
    ((OgSpec.descriptor [] (.owned intT) []), 85),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 86),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 87),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 88),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 89),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 90),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 91)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 4)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 5),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0 : Int)))]) (.ignore 6)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 7),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0 : Int)))]) (.ignore 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 3 11),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 12)),
    (.declare 1 13),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 14)),
    (.openRegion (.iter 14 14) 15),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.test 16 20)),
    (.openRegion .block 17)] ++
    [
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (3, [])))]))]))]) (.ignore 18)),
    (.fallTo 19),
    .continueLoop,
    (.fallTo 21),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 23),
    (.declare 9 24),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (9, [])) 25)),
    (.declare 10 26),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (10, [])) 27)),
    (.declare 11 28),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (11, [])) 29)),
    (.declare 0 30),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 31)),
    (.openRegion .block 32),
    (.declare 1 33),
    (.declare 12 34)] ++
    [
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (12, [])) 35)),
    (.eval (.call 0 [(.lend (.Owner (12, [])))]) (.store (.Owner (1, [])) 36)),
    (.perform (.watch 9 (1, []) []) 37),
    (.openRegion (.iter 37 37) 38),
    (.perform (.touch 9) 39),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.test 40 44)),
    (.openRegion .block 41),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeExpr (.call 5 [(.lend (.Owner (9, [])))]))]) (.ignore 42)),
    (.fallTo 43),
    .continueLoop,
    (.perform (.last 9) 45),
    (.fallTo 46),
    (.fallTo 47),
    (.declare 3 48),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 49)),
    (.openRegion .block 50),
    (.declare 4 51)] ++
    [
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 52)),
    (.perform (.watch 10 (4, []) []) 53),
    (.openRegion (.iter 53 53) 54),
    (.perform (.touch 10) 55),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 56 61)),
    (.openRegion .block 57),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeExpr (.call 5 [(.lend (.Owner (10, [])))]))]) (.ignore 58)),
    (.eval (.call 7 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 59)),
    (.fallTo 60),
    .continueLoop,
    (.perform (.last 10) 62),
    (.fallTo 63),
    (.fallTo 64),
    (.declare 6 65),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 66)),
    (.openRegion .block 67),
    (.declare 7 68)] ++
    [
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (7, [])) 69)),
    (.perform (.watch 11 (7, []) []) 70),
    (.openRegion (.iter 70 70) 71),
    (.perform (.touch 11) 72),
    (.eval (.call 5 [(.lend (.Owner (7, [])))]) (.test 73 78)),
    (.openRegion .block 74),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.ignore 75)),
    (.eval (.call 9 [(.lend (.Owner (6, []))), (.lend (.Owner (11, [])))]) (.store (.Owner (6, [])) 76)),
    (.fallTo 77),
    .continueLoop,
    (.perform (.last 11) 79),
    (.fallTo 80),
    (.fallTo 81),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 82),
    (.perform (.inspect (.copyInt (.Owner (6, [])))) 83),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 84)),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForTemp.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 9 [off, off, hole, off] [],
    row 10 [off, off, hole, off] [((.lOpen .block), [])],
    row 11 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 13 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 14 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 15 [off, onBit, hole, onBit] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 16 [off, onBit, hole, onBit] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 20 [off, onBit, hole, onBit] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 17 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 21 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 18 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 19 [off, onBit, hole, onBit] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 22 [off, off, hole, off, off, hole, off, off, hole, off, off, off, off] [],
    row 23 [off, off, hole, off, off, hole, off, off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 24 [off, off, hole, off, off, hole, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 9)])],
    row 25 [off, off, hole, off, off, hole, off, off, hole, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 9)])],
    row 26 [off, off, hole, off, off, hole, off, off, hole, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 9)])],
    row 27 [off, off, hole, off, off, hole, off, off, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 9)])],
    row 28 [off, off, hole, off, off, hole, off, off, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 29 [off, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 30 [off, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 31 [onBit, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])]] ++
    [
    row 32 [onBit, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 33 [onBit, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 34 [onBit, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 35 [onBit, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 36 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 37 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), []),
    row 38 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), []),
    row 39 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), []),
    row 40 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), []),
    row 44 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), [])] ++
    [
    row 41 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), []),
    row 45 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 42 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), []),
    row 46 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 43 [onBit, onBit, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(9, (.loan (.loc (1, []))))], [(9, [])]), []),
    row 47 [onBit, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 48 [onBit, off, hole, off, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 49 [onBit, off, hole, onBit, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 50 [onBit, off, hole, onBit, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 51 [onBit, off, hole, onBit, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])]] ++
    [
    row 52 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 53 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 54 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 55 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 56 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 61 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 57 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 62 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 58 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 63 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])]] ++
    [
    row 59 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 64 [onBit, off, hole, onBit, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 60 [onBit, off, hole, onBit, onBit, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 53 53)), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(10, (.loan (.loc (4, []))))], [(10, [])]), []),
    row 65 [onBit, off, hole, onBit, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 66 [onBit, off, hole, onBit, off, hole, onBit, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 67 [onBit, off, hole, onBit, off, hole, onBit, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 68 [onBit, off, hole, onBit, off, hole, onBit, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 69 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 70 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), []),
    row 71 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), [])] ++
    [
    row 72 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), []),
    row 73 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), []),
    row 78 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), []),
    row 74 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), []),
    row 79 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 75 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), []),
    row 80 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 76 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), []),
    row 81 [onBit, off, hole, onBit, off, hole, onBit, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 77 [onBit, off, hole, onBit, off, hole, onBit, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 70 70)), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])] (([(11, (.loan (.loc (7, []))))], [(11, [])]), [])] ++
    [
    row 82 [onBit, off, hole, onBit, off, hole, onBit, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 83 [onBit, off, hole, onBit, off, hole, onBit, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])],
    row 84 [onBit, off, hole, onBit, off, hole, onBit, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 0), (.retireLocal 11), (.retireLocal 10), (.retireLocal 9)])]],
    [
    row 85 [] []],
    [
    row 86 [off, onBit] []],
    [
    row 87 [off] []],
    [
    row 88 [onBit] []],
    [
    row 89 [off, onBit] []],
    [
    row 90 [off] []],
    [
    row 91 [off, off] []]] := by rfl

theorem request_eq : request OgForTemp.ifc OgForTemp.own OgForTemp.ph OgForTemp.main_rows
    OgForTemp.start OgForTemp.result OgForTemp.after := rfl

theorem verdict_type : validate11 OgForTemp.g OgForTemp.ifc OgForTemp.own OgForTemp.ph
    OgForTemp.evidence 0 OgForTemp.start OgForTemp.main_rows OgForTemp.result OgForTemp.after = true :=
  OgForTemp.verdict

end Core0.OgForTemp.Contracts

namespace Core0.OgForTempBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForTempBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, unitT, intT, intT]), 18),
    ((OgSpec.descriptor [] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 49),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 50),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 51),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 52),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 53)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.borrow .Shared (.Via 0 []) 7),
    (.openRegion (.iter 7 7) 8),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 9 13)),
    (.openRegion .block 10),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 5 [(.takeExpr (.call 3 [(.lend (.Owner (3, [])))]))]))]) (.ignore 11)),
    (.fallTo 12),
    .continueLoop,
    (.fallTo 14),
    (.endChild 15),
    (.fallTo 16),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.ignore 17))] ++
    [
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 19),
    (.declare 5 20),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 21)),
    (.declare 6 22),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 23)),
    (.declare 0 24),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 25)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.ignore 26)),
    (.perform (.watch 1 (0, []) []) 27),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 29)),
    (.openRegion .block 30),
    (.declare 3 31),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 32)),
    (.perform (.watch 5 (3, []) []) 33),
    (.openRegion (.iter 33 33) 34)] ++
    [
    (.perform (.touch 5) 35),
    (.eval (.call 3 [(.lend (.Owner (3, [])))]) (.test 36 40)),
    (.openRegion .block 37),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 38)),
    (.fallTo 39),
    .continueLoop,
    (.perform (.last 5) 41),
    (.fallTo 42),
    (.fallTo 43),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 44),
    (.perform (.touch 1) 45),
    (.perform (.last 1) 46),
    (.perform (.last 1) 47),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForTempBad.evidence = [
    [
    row 1 [off, off, hole, off] [],
    row 2 [off, off, hole, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [off, onBit, hole, onBit] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [off, onBit, hole, onBit] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 13 [off, onBit, hole, onBit] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 10 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 14 [off, onBit, hole, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 15 [off, onBit, hole, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [off, onBit, hole, onBit] [((.lOpen (.iter 7 7)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 16 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 17 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 18 [off, hole, off, off, hole, off, off] [],
    row 19 [off, hole, off, off, hole, off, off] [((.lOpen .block), [])],
    row 20 [off, hole, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 21 [off, hole, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 22 [off, hole, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 23 [off, hole, off, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 24 [off, hole, off, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])],
    row 25 [onBit, hole, off, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])],
    row 26 [onBit, hole, off, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])],
    row 27 [onBit, hole, off, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 28 [onBit, hole, off, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 29 [onBit, hole, onBit, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 30 [onBit, hole, onBit, off, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 31 [onBit, hole, onBit, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 6), (.retireLocal 5)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 48 [] []],
    [
    row 49 [off] []],
    [
    row 50 [off, onBit] []],
    [
    row 51 [onBit] []],
    [
    row 52 [off] []],
    [
    row 53 [off, off] []]] := by rfl

theorem request_eq : request OgForTempBad.ifc OgForTempBad.own OgForTempBad.ph OgForTempBad.main_rows
    OgForTempBad.start OgForTempBad.result OgForTempBad.after := rfl

theorem verdict_type : validate11 OgForTempBad.g OgForTempBad.ifc OgForTempBad.own OgForTempBad.ph
    OgForTempBad.evidence 0 OgForTempBad.start OgForTempBad.main_rows OgForTempBad.result OgForTempBad.after = false :=
  OgForTempBad.verdict

end Core0.OgForTempBad.Contracts
