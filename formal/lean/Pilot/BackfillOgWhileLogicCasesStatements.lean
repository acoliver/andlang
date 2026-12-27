import Pilot.BackfillOgWhileLogicCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgWhileLogic.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgWhileLogic.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT]), 24),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT]), 43),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT]), 73),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 92),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 93),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 94),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 95),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT (.record unitT intT))) []), 96),
    ((OgSpec.descriptor [] (.owned intT) []), 97),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 98)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (48 : Int)))])), (.takeExpr (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (57 : Int)))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.declare 3 10),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeExpr (.call 7 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 4 14),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 15)),
    (.eval (.call 0 [(.lend (.Owner (4, [])))]) (.store (.Owner (3, [])) 16)),
    (.fallTo 17)] ++
    [
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 18 22)),
    (.openRegion .block 19),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 20)),
    (.fallTo 21),
    .continueLoop,
    (.fallTo 23),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 25),
    (.declare 3 26),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 27)),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 29)),
    (.openRegion (.iter 29 29) 30),
    (.declare 4 31),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeExpr (.call 7 [(.lend (.Via 0 []))]))]) (.store (.Owner (4, [])) 32)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 33 36)),
    (.openRegion .block 34)] ++
    [
    (.eval (.call 8 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (4, [])) 35)),
    (.fallTo 36),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 37 41)),
    (.openRegion .block 38),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 39)),
    (.fallTo 40),
    .continueLoop,
    (.fallTo 42),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 44),
    (.declare 2 45),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 46)),
    (.openRegion (.iter 46 46) 47),
    (.declare 3 48),
    (.eval (.call 6 [(.takeExpr (.call 7 [(.lend (.Via 0 []))])), (.takeLiteral (.int (0 : Int)))]) (.store (.Owner (3, [])) 49)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 50 65)),
    (.openRegion .block 51)] ++
    [
    (.declare 4 52),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (4, [])) 53)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 63 54)),
    (.openRegion .block 55),
    (.declare 5 56),
    (.eval (.call 6 [(.takeExpr (.call 7 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [])) 57)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 58 61)),
    (.openRegion .block 59),
    (.eval (.call 8 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.store (.Owner (5, [])) 60)),
    (.fallTo 61),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (4, [])) 62)),
    (.fallTo 63),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (3, [])) 64)),
    (.fallTo 65),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 66 71)),
    (.openRegion .block 67),
    (.eval (.call 9 [(.lend (.Via 0 []))]) (.ignore 68))] ++
    [
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 69)),
    (.fallTo 70),
    .continueLoop,
    (.fallTo 72),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 74),
    (.declare 2 75),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 76)),
    (.declare 0 77),
    (.eval (.call 10 []) (.store (.Owner (0, [])) 78)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 79)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5 : Int)))]) (.ignore 80)),
    (.declare 1 81),
    (.declare 3 82),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 83)),
    (.eval (.call 1 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 84)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 85)] ++
    [
    (.declare 4 86),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (4, [])) 87)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.ignore 88)),
    (.declare 5 89),
    (.eval (.atom (.lit (.int (9 : Int)))) (.store (.Owner (5, [])) 90)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 91)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgWhileLogic.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, off, off, off, off] [],
    row 6 [off, off, off, off, off] [((.lOpen .block), [])],
    row 7 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, off, onBit, off, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 10 [off, off, onBit, off, off] [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 11 [off, off, onBit, onBit, off] [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 12 [off, off, onBit, onBit, off] [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 17 [off, off, onBit, onBit, off] [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 13 [off, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 18 [off, off, onBit, onBit, off] [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 22 [off, off, onBit, onBit, off] [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 14 [off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 19 [off, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 23 [off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 15 [off, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 20 [off, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 16 [off, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 21 [off, off, onBit, onBit, off] [((.lOpen (.iter 8 8)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 24 [off, off, off, off, off] [],
    row 25 [off, off, off, off, off] [((.lOpen .block), [])],
    row 26 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 27 [off, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 28 [off, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 29 [off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 30 [off, off, onBit, onBit, off] [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 31 [off, off, onBit, onBit, off] [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 32 [off, off, onBit, onBit, onBit] [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 33 [off, off, onBit, onBit, onBit] [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]] ++
    [
    row 36 [off, off, onBit, onBit, onBit] [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 34 [off, off, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 37 [off, off, onBit, onBit, onBit] [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 41 [off, off, onBit, onBit, onBit] [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 35 [off, off, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 38 [off, off, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 42 [off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 39 [off, off, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 40 [off, off, onBit, onBit, onBit] [((.lOpen (.iter 29 29)), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])]],
    [
    row 43 [off, off, off, off, off, off] [],
    row 44 [off, off, off, off, off, off] [((.lOpen .block), [])],
    row 45 [off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 46 [off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 47 [off, off, onBit, off, off, off] [((.lOpen (.iter 46 46)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 48 [off, off, onBit, off, off, off] [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 49 [off, off, onBit, onBit, off, off] [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 50 [off, off, onBit, onBit, off, off] [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 65 [off, off, onBit, onBit, off, off] [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 51 [off, off, onBit, onBit, off, off] [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 66 [off, off, onBit, onBit, off, off] [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 71 [off, off, onBit, onBit, off, off] [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 52 [off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 67 [off, off, onBit, onBit, off, off] [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 72 [off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 53 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 68 [off, off, onBit, onBit, off, off] [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 63 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 54 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 69 [off, off, onBit, onBit, off, off] [((.lOpen .block), []), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 64 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 55 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 70 [off, off, onBit, onBit, off, off] [((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 56 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 57 [off, off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 58 [off, off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 61 [off, off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 59 [off, off, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 62 [off, off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 60 [off, off, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 46 46)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 73 [off, off, off, off, off, off] [],
    row 74 [off, off, off, off, off, off] [((.lOpen .block), [])],
    row 75 [off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 76 [off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 77 [off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 78 [onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 79 [onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 80 [onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 81 [onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 82 [onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]] ++
    [
    row 83 [onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 84 [onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 85 [onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 86 [onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 87 [onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 88 [onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 89 [onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 90 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 91 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]],
    [
    row 92 [off, onBit] []],
    [
    row 93 [onBit, onBit] []],
    [
    row 94 [off] []],
    [
    row 95 [off, off] []],
    [
    row 96 [off] []],
    [
    row 97 [] []],
    [
    row 98 [off, onBit] []]] := by rfl

theorem request_eq : request OgWhileLogic.ifc OgWhileLogic.own OgWhileLogic.ph OgWhileLogic.main_rows
    OgWhileLogic.start OgWhileLogic.result OgWhileLogic.after := rfl

theorem verdict_type : validate11 OgWhileLogic.g OgWhileLogic.ifc OgWhileLogic.own OgWhileLogic.ph
    OgWhileLogic.evidence 0 OgWhileLogic.start OgWhileLogic.main_rows OgWhileLogic.result OgWhileLogic.after = true :=
  OgWhileLogic.verdict

end Core0.OgWhileLogic.Contracts

namespace Core0.OgWhileLogicBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgWhileLogicBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 30),
    ((OgSpec.descriptor [] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 36),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 39)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeExpr (.call 2 []))]) (.ignore 7)),
    (.perform (.watch 2 (1, []) []) 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.declare 5 12),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 0 []))]) (.store (.Owner (5, [])) 13)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 14 20)),
    (.openRegion .block 15),
    (.declare 6 16),
    (.perform (.touch 2) 17)] ++
    [
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 18)),
    (.eval (.call 4 [(.lend (.Owner (6, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (5, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 21 26)),
    (.openRegion .block 22),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeExpr (.call 2 []))]) (.ignore 23)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 24)),
    (.fallTo 25),
    .continueLoop,
    (.fallTo 27),
    (.perform (.last 2) 28),
    (.perform (.last 2) 29),
    (.eval (.atom (.copyInt (.Owner (3, [])))) .give),
    (.openRegion .block 31),
    (.declare 0 32),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (0, [])) 33)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 34))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgWhileLogicBad.evidence = [
    [
    row 1 [off, off, hole, off, off, off, off] [],
    row 2 [off, off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [off, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [off, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 6 [off, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 7 [off, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 8 [off, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 9 [off, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 10 [off, onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 11 [off, onBit, hole, onBit, onBit, off, off] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 12 [off, onBit, hole, onBit, onBit, off, off] [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 13 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 14 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 20 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 15 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 21 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 26 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 16 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 22 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 27 [off, onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 17 [off, onBit, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 28 [off, onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 18 [off, onBit, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 29 [off, onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 19 [off, onBit, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 10 10)), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])],
    [
    row 30 [off] [],
    row 31 [off] [((.lOpen .block), [])],
    row 32 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 33 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 34 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 35 [] []],
    [
    row 36 [off, onBit] []],
    [
    row 37 [off, off] []],
    [
    row 38 [off] []],
    [
    row 39 [off, onBit] []]] := by rfl

theorem request_eq : request OgWhileLogicBad.ifc OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.main_rows
    OgWhileLogicBad.start OgWhileLogicBad.result OgWhileLogicBad.after := rfl

theorem verdict_type : validate11 OgWhileLogicBad.g OgWhileLogicBad.ifc OgWhileLogicBad.own OgWhileLogicBad.ph
    OgWhileLogicBad.evidence 0 OgWhileLogicBad.start OgWhileLogicBad.main_rows OgWhileLogicBad.result OgWhileLogicBad.after = false :=
  OgWhileLogicBad.verdict

end Core0.OgWhileLogicBad.Contracts
