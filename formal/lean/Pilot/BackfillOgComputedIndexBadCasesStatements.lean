import Pilot.BackfillOgComputedIndexBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgComputedIndexBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgComputedIndexBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 16),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 17)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.declare 1 8),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 9)),
    (.perform (.watch 2 (0, []) []) 10),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 11)),
    (.perform (.touch 2) 12),
    (.perform (.last 2) 13),
    (.perform (.last 2) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgComputedIndexBad.evidence = [
    [
    row 1 [off, off, hole, off] [],
    row 2 [off, off, hole, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 8 [onBit, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 9 [onBit, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 10 [onBit, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 15 [] []],
    [
    row 16 [off, onBit] []],
    [
    row 17 [off] []]] := by rfl

theorem request_eq : request OgComputedIndexBad.ifc OgComputedIndexBad.own OgComputedIndexBad.ph OgComputedIndexBad.main_rows
    OgComputedIndexBad.start OgComputedIndexBad.result OgComputedIndexBad.after := rfl

theorem verdict_type : validate11 OgComputedIndexBad.g OgComputedIndexBad.ifc OgComputedIndexBad.own OgComputedIndexBad.ph
    OgComputedIndexBad.evidence 0 OgComputedIndexBad.start OgComputedIndexBad.main_rows OgComputedIndexBad.result OgComputedIndexBad.after = false :=
  OgComputedIndexBad.verdict

end Core0.OgComputedIndexBad.Contracts

namespace Core0.OgContinue.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgContinue.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, unitT, intT, unitT, intT, intT, intT, intT, intT, intT, intT, unitT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 75),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT]), 81),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 93),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 94),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 95),
    ((OgSpec.descriptor [] (.owned intT) []), 96),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 97)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 10 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (10, [])) 4)),
    (.declare 11 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (11, [])) 6)),
    (.declare 2 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 10 17)),
    (.openRegion .block 11),
    (.eval (.call 4 [(.lend (.Owner (10, []))), (.lend (.Via 1 []))]) (.test 12 14)),
    (.openRegion .block 13),
    .continueLoop,
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (10, [])))]) (.store (.Owner (2, [])) 15)),
    (.fallTo 16),
    .continueLoop] ++
    [
    (.fallTo 18),
    (.declare 4 19),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 20)),
    (.openRegion (.iter 20 20) 21),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 22 31)),
    (.openRegion .block 23),
    (.eval (.call 5 [(.lend (.Owner (4, []))), (.takeLiteral (.int (0 : Int)))]) (.test 24 27)),
    (.openRegion .block 25),
    (.eval (.call 5 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (4, [])) 26)),
    .continueLoop,
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (11, [])))]) (.store (.Owner (2, [])) 28)),
    (.fallTo 29),
    (.eval (.call 5 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (4, [])) 30)),
    .continueLoop,
    (.fallTo 32),
    (.declare 6 33),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 34))] ++
    [
    (.openRegion (.iter 34 34) 35),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.takeLiteral (.int (3 : Int)))]) (.test 36 44)),
    (.openRegion .block 37),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (6, [])) 38)),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.takeLiteral (.int (2 : Int)))]) (.test 39 41)),
    (.openRegion .block 40),
    .continueLoop,
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 42)),
    (.fallTo 43),
    .continueLoop,
    (.fallTo 45),
    (.declare 7 46),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (7, [])) 47)),
    (.declare 12 48),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (12, [])) 49)),
    (.openRegion (.iter 49 49) 50),
    (.eval (.call 4 [(.lend (.Owner (7, []))), (.lend (.Owner (12, [])))]) (.test 51 60))] ++
    [
    (.openRegion .block 52),
    (.eval (.call 5 [(.lend (.Owner (7, []))), (.takeLiteral (.int (1 : Int)))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.call 5 [(.lend (.Owner (7, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (7, [])) 55)),
    .continueLoop,
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (2, [])) 57)),
    (.fallTo 58),
    (.eval (.call 5 [(.lend (.Owner (7, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (7, [])) 59)),
    .continueLoop,
    (.fallTo 61),
    (.declare 8 62),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (8, [])) 63)),
    (.declare 9 64),
    (.openRegion (.iter 64 64) 65),
    (.openRegion .block 66),
    (.eval (.call 5 [(.lend (.Owner (8, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (8, [])) 67)),
    (.eval (.call 5 [(.lend (.Owner (8, []))), (.takeLiteral (.int (3 : Int)))]) (.test 68 70))] ++
    [
    (.openRegion .block 69),
    .continueLoop,
    (.eval (.atom (.copyInt (.Owner (8, [])))) (.store (.Owner (9, [])) 71)),
    (.eval (.atom (.lit (.unit ()))) .leave),
    (.declare 14 73),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (9, [])))]) (.store (.Owner (14, [])) 74)),
    (.eval (.atom (.move (14, []))) .give),
    (.openRegion .block 76),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 77 80)),
    (.openRegion .block 78),
    (.perform (.inspect (.copyInt (.Via 0 []))) 79),
    (.perform .raise 80),
    (.eval (.atom (.copyInt (.Via 0 []))) .give),
    (.openRegion .block 82),
    (.declare 0 83),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 84)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 85))] ++
    [
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (9 : Int)))]) (.ignore 86)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2 : Int)))]) (.ignore 87)),
    (.declare 1 88),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (1, [])) 89)),
    (.declare 2 90),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 91)),
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.ignore 92)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, some ((.Owner (13, [])), 72), none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgContinue.evidence = [
    [
    row 1 [off, off, off, hole, off, hole, off, off, off, off, off, off, off, hole, off] [],
    row 2 [off, off, off, hole, off, hole, off, off, off, off, off, off, off, hole, off] [((.lOpen .block), [])],
    row 3 [off, off, off, hole, off, hole, off, off, off, off, off, off, off, hole, off] [((.lOpen .block), [(.retireLocal 10)])],
    row 4 [off, off, off, hole, off, hole, off, off, off, off, onBit, off, off, hole, off] [((.lOpen .block), [(.retireLocal 10)])],
    row 5 [off, off, off, hole, off, hole, off, off, off, off, onBit, off, off, hole, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10)])],
    row 6 [off, off, off, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10)])],
    row 7 [off, off, off, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 8 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 9 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 10 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]] ++
    [
    row 17 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 11 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 18 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 12 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 14 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 19 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 13 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 15 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 20 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 16 [off, off, onBit, hole, off, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]] ++
    [
    row 21 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 22 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 31 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 23 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 32 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 24 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 27 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 33 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 25 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 28 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]] ++
    [
    row 34 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 26 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 29 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 35 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 30 [off, off, onBit, hole, onBit, hole, off, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 20 20)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 36 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 44 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 37 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 45 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 38 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]] ++
    [
    row 46 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 39 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 41 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 47 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 40 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 42 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 48 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, off, hole, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 43 [off, off, onBit, hole, onBit, hole, onBit, off, off, off, onBit, onBit, off, hole, off] [((.lOpen (.iter 34 34)), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 49 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 50 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]] ++
    [
    row 51 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 60 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 52 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 61 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 53 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 56 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 62 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 54 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 57 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 63 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]] ++
    [
    row 55 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 58 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 64 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 59 [off, off, onBit, hole, onBit, hole, onBit, onBit, off, off, onBit, onBit, onBit, hole, off] [((.lOpen (.iter 49 49)), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 65 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 66 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 67 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 68 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 70 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 69 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, off, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]] ++
    [
    row 71 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, onBit, onBit, onBit, onBit, hole, off] [((.lOpen .block), []), ((.lOpen (.iter 64 64)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 72 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, onBit, onBit, onBit, onBit, (.unit true), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 73 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, onBit, onBit, onBit, onBit, (.unit true), off] [((.lOpen .block), [(.retireLocal 14), (.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])],
    row 74 [off, off, onBit, hole, onBit, hole, onBit, onBit, onBit, onBit, onBit, onBit, onBit, (.unit true), onBit] [((.lOpen .block), [(.retireLocal 14), (.retireLocal 9), (.retireLocal 8), (.retireLocal 12), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 11), (.retireLocal 10)])]],
    [
    row 75 [off] [],
    row 76 [off] [((.lOpen .block), [])],
    row 77 [off] [((.lOpen .block), [])],
    row 80 [off] [((.lOpen .block), [])],
    row 78 [off] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 79 [off] [((.lOpen .block), []), ((.lOpen .block), [])]],
    [
    row 81 [off, off, off] [],
    row 82 [off, off, off] [((.lOpen .block), [])],
    row 83 [off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 84 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 85 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 86 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 87 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 88 [onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 89 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 90 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 91 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 92 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 93 [off] []],
    [
    row 94 [off, off] []],
    [
    row 95 [off, onBit] []],
    [
    row 96 [] []],
    [
    row 97 [off, onBit] []]] := by rfl

theorem request_eq : request OgContinue.ifc OgContinue.own OgContinue.ph OgContinue.main_rows
    OgContinue.start OgContinue.result OgContinue.after := rfl

theorem verdict_type : validate11 OgContinue.g OgContinue.ifc OgContinue.own OgContinue.ph
    OgContinue.evidence 0 OgContinue.start OgContinue.main_rows OgContinue.result OgContinue.after = true :=
  OgContinue.verdict

end Core0.OgContinue.Contracts

namespace Core0.OgContinueBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgContinueBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 31),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 32)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (3, []) []) 7),
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 9)),
    (.openRegion (.iter 9 9) 10),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (3 : Int)))]) (.test 11 25)),
    (.openRegion .block 12),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 13)),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (2 : Int)))]) (.test 14 18)),
    (.openRegion .block 15),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 16)),
    (.perform (.touch 1) 17)] ++
    [
    (.fallTo 18),
    (.perform (.watch 1 (0, []) []) 19),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (5 : Int)))]) (.test 20 22)),
    (.openRegion .block 21),
    .continueLoop,
    (.perform (.watch 1 (3, []) []) 23),
    (.fallTo 24),
    .continueLoop,
    (.fallTo 26),
    (.perform (.touch 1) 27),
    (.perform (.last 1) 28),
    (.perform (.last 1) 29),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgContinueBad.evidence = [
    [
    row 1 [off, hole, off, off] [],
    row 2 [off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 8 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 10 [onBit, hole, onBit, onBit] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit, onBit] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 25 [onBit, hole, onBit, onBit] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 12 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 26 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 13 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 27 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 14 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 18 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 28 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 15 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])] ++
    [
    row 19 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 29 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 16 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 20 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 22 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 21 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 23 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 24 [onBit, hole, onBit, onBit] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])] ++
    [
    row 10 [onBit, hole, onBit, onBit] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 11 [onBit, hole, onBit, onBit] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 25 [onBit, hole, onBit, onBit] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 12 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 26 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 13 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 27 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 14 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 18 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 30 [] []],
    [
    row 31 [off, onBit] []],
    [
    row 32 [off] []]] := by rfl

theorem request_eq : request OgContinueBad.ifc OgContinueBad.own OgContinueBad.ph OgContinueBad.main_rows
    OgContinueBad.start OgContinueBad.result OgContinueBad.after := rfl

theorem verdict_type : validate11 OgContinueBad.g OgContinueBad.ifc OgContinueBad.own OgContinueBad.ph
    OgContinueBad.evidence 0 OgContinueBad.start OgContinueBad.main_rows OgContinueBad.result OgContinueBad.after = false :=
  OgContinueBad.verdict

end Core0.OgContinueBad.Contracts

namespace Core0.OgCopyArrayBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyArrayBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) [intT]), 7),
    ((OgSpec.descriptor [(.byMut, intT), (.byMut, intT)] (.owned unitT) [intT]), 12),
    ((OgSpec.descriptor [] (.owned unitT) []), 20),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 22)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (7 : Int)))) (.store (.Owner (1, [])) 4)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 5),
    (.eval (.atom (.move (1, []))) (.store (.Via 0 []) 6)),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 10)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 2 []))]) (.store (.Via 0 []) 11)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 13),
    (.declare 2 14),
    (.borrow .Shared (.Via 1 []) 15),
    (.eval (.call 0 [(.lend (.Via 2 []))]) (.store (.Owner (2, [])) 16)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Via 2 [])), (.lend (.Owner (2, [])))]) (.ignore 17))] ++
    [
    (.endChild 18),
    (.fallTo 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyArrayBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, off] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 7 [off, off, off, off] [],
    row 8 [off, off, off, off] [((.lOpen .block), [])],
    row 9 [off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 10 [off, off, off, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 11 [off, off, off, onBit] [((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 12 [off, off, off] [],
    row 13 [off, off, off] [((.lOpen .block), [])],
    row 14 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 15 [off, off, off] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 20 [] [],
    row 21 [] [((.lOpen .block), [])]],
    [
    row 22 [off, off] []]] := by rfl

theorem request_eq : request OgCopyArrayBad.ifc OgCopyArrayBad.own OgCopyArrayBad.ph OgCopyArrayBad.main_rows
    OgCopyArrayBad.start OgCopyArrayBad.result OgCopyArrayBad.after := rfl

theorem verdict_type : validate11 OgCopyArrayBad.g OgCopyArrayBad.ifc OgCopyArrayBad.own OgCopyArrayBad.ph
    OgCopyArrayBad.evidence 0 OgCopyArrayBad.start OgCopyArrayBad.main_rows OgCopyArrayBad.result OgCopyArrayBad.after = false :=
  OgCopyArrayBad.verdict

end Core0.OgCopyArrayBad.Contracts

namespace Core0.OgCopyLend.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyLend.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) (.record intT intT)), intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) (.record intT intT))), (.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) []), 13),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) (.record intT intT))), (.byBorrow, intT)] (.owned unitT) [intT, intT, intT, intT, intT]), 17),
    ((OgSpec.descriptor [] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 38)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 4)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (0, [.Fst, .Snd])) 5)),
    (.eval (.call 3 []) (.store (.Owner (0, [.Snd, .Fst])) 6)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd, .Snd])) 7)),
    (.declare 1 8),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [])) 9)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 10)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 11),
    (.eval (.call 4 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 12)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 14),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 4 [(.lend (.Via 1 []))]))]) (.ignore 15)),
    (.eval (.call 6 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 6 [(.lend (.Via 3 [])), (.takeExpr (.call 4 [(.lend (.Via 2 []))]))]))]) (.store (.Via 0 [.Snd, .Snd]) 16)),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 2 19),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 20)),
    (.declare 3 21),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 22)),
    (.declare 4 23),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 24)),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Fst]))) (.store (.Owner (3, [])) 25)),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (4, [])) 26)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (2, []))), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 27)),
    (.declare 5 28),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 29)),
    (.declare 6 30),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 31)),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Fst]))) (.store (.Owner (5, [])) 32)),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Snd]))) (.store (.Owner (6, [])) 33)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (2, []))), (.lend (.Owner (5, []))), (.lend (.Owner (6, [])))]) (.ignore 34))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyLend.evidence = [
    [
    row 1 [(.record (.record off off) (.record off off)), off] [],
    row 2 [(.record (.record off off) (.record off off)), off] [((.lOpen .block), [])],
    row 3 [(.record (.record off off) (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record (.record onBit off) (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record (.record onBit onBit) (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record (.record onBit onBit) (.record onBit off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record (.record onBit onBit) (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record (.record onBit onBit) (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record (.record onBit onBit) (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record (.record onBit onBit) (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [(.record (.record onBit onBit) (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [(.record (.record onBit onBit) (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 13 [(.record (.record off off) (.record off off)), off, off, off] [],
    row 14 [(.record (.record off off) (.record off off)), off, off, off] [((.lOpen .block), [])],
    row 15 [(.record (.record off off) (.record off off)), off, off, off] [((.lOpen .block), [])],
    row 16 [(.record (.record off off) (.record off off)), off, off, off] [((.lOpen .block), [])]],
    [
    row 17 [(.record (.record off off) (.record off off)), off, off, off, off, off, off] [],
    row 18 [(.record (.record off off) (.record off off)), off, off, off, off, off, off] [((.lOpen .block), [])],
    row 19 [(.record (.record off off) (.record off off)), off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 20 [(.record (.record off off) (.record off off)), off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 21 [(.record (.record off off) (.record off off)), off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 22 [(.record (.record off off) (.record off off)), off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 23 [(.record (.record off off) (.record off off)), off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 24 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 25 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 26 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 27 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 28 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 29 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 30 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 31 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 32 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 33 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 34 [(.record (.record off off) (.record off off)), off, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 35 [] []],
    [
    row 36 [off] []],
    [
    row 37 [off, onBit] []],
    [
    row 38 [off, onBit] []]] := by rfl

theorem request_eq : request OgCopyLend.ifc OgCopyLend.own OgCopyLend.ph OgCopyLend.main_rows
    OgCopyLend.start OgCopyLend.result OgCopyLend.after := rfl

theorem verdict_type : validate11 OgCopyLend.g OgCopyLend.ifc OgCopyLend.own OgCopyLend.ph
    OgCopyLend.evidence 0 OgCopyLend.start OgCopyLend.main_rows OgCopyLend.result OgCopyLend.after = true :=
  OgCopyLend.verdict

end Core0.OgCopyLend.Contracts

namespace Core0.OgCopyLendBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyLendBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) (.record intT intT))), (.byTake, (.record intT intT))] (.owned intT) [intT, intT, intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) (.record intT intT)), (.record intT intT)]), 13),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) (.record intT intT))), (.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) []), 23),
    ((OgSpec.descriptor [] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 30)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) .give),
    (.openRegion .block 4),
    (.declare 3 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 6)),
    (.declare 2 7),
    (.eval (.call 0 [(.takeMove (1, []))]) (.store (.Owner (2, [])) 8)),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 10)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (4, [])) 11)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 12)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 16)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (0, [.Fst, .Snd])) 17))] ++
    [
    (.eval (.call 4 []) (.store (.Owner (0, [.Snd, .Fst])) 18)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd, .Snd])) 19)),
    (.declare 1 20),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (1, [])) 21)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 22)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 24),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 6 [(.lend (.Via 1 []))]))]) (.ignore 25)),
    (.eval (.call 7 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 6 [(.lend (.Via 2 []))]))]) (.store (.Via 0 [.Snd, .Snd]) 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyLendBad.evidence = [
    [
    row 1 [(.record onBit onBit)] [],
    row 2 [(.record onBit onBit)] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) (.record off off)), (.record onBit onBit), off, off, off] [],
    row 4 [(.record (.record off off) (.record off off)), (.record onBit onBit), off, off, off] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) (.record off off)), (.record onBit onBit), off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 6 [(.record (.record off off) (.record off off)), (.record onBit onBit), off, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 7 [(.record (.record off off) (.record off off)), (.record onBit onBit), off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 8 [(.record (.record off off) (.record off off)), (.record off off), onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 9 [(.record (.record off off) (.record off off)), (.record off off), onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 10 [(.record (.record off off) (.record off off)), (.record off off), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]],
    [
    row 13 [(.record (.record off off) (.record off off)), (.record off off)] [],
    row 14 [(.record (.record off off) (.record off off)), (.record off off)] [((.lOpen .block), [])],
    row 15 [(.record (.record off off) (.record off off)), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record (.record onBit off) (.record off off)), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record (.record onBit onBit) (.record off off)), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [(.record (.record onBit onBit) (.record onBit off)), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 21 [(.record (.record onBit onBit) (.record onBit onBit)), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 23 [(.record (.record off off) (.record off off)), off, off] [],
    row 24 [(.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [])],
    row 25 [(.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [])],
    row 26 [(.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [])]],
    [
    row 27 [] []],
    [
    row 28 [off, onBit] []],
    [
    row 29 [off] []],
    [
    row 30 [off, onBit] []]] := by rfl

theorem request_eq : request OgCopyLendBad.ifc OgCopyLendBad.own OgCopyLendBad.ph OgCopyLendBad.main_rows
    OgCopyLendBad.start OgCopyLendBad.result OgCopyLendBad.after := rfl

theorem verdict_type : validate11 OgCopyLendBad.g OgCopyLendBad.ifc OgCopyLendBad.own OgCopyLendBad.ph
    OgCopyLendBad.evidence 0 OgCopyLendBad.start OgCopyLendBad.main_rows OgCopyLendBad.result OgCopyLendBad.after = false :=
  OgCopyLendBad.verdict

end Core0.OgCopyLendBad.Contracts

namespace Core0.OgCopyParts.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyParts.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) unitT)))] (.owned intT) [(.record intT intT), intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT), (.record intT intT), (.record intT (.record (.record intT intT) unitT))]), 13),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) unitT)))] (.owned intT) []), 31)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 9)),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.call 2 [(.lend (.Via 0 [.Snd, .Fst]))]) (.store (.Owner (1, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (1, [.Fst]))), (.lend (.Owner (1, [.Snd])))]) (.store (.Owner (2, [])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (0, [])) 16)),
    (.declare 1 17)] ++
    [
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst])) 19)),
    (.declare 2 20),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 21)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 22)),
    (.declare 3 23),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))) (.store (.Owner (3, [])) 24)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (3, [.Snd, .Fst, .Fst])) 25)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (3, [.Snd, .Fst, .Snd])) 26)),
    (.eval (.call 0 [(.lend (.Owner (3, [])))]) (.ignore 27)),
    (.perform (.inspect (.copyInt (.Owner (1, [.Fst])))) 28),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyParts.evidence = [
    [
    row 1 [(.record off (.record (.record off off) hole)), (.record off off), off] [],
    row 2 [(.record off (.record (.record off off) hole)), (.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off (.record (.record off off) hole)), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off (.record (.record off off) hole)), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [(.record off (.record (.record off off) hole)), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [(.record off (.record (.record off off) hole)), (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record off (.record (.record off off) hole)), (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 6 [(.record off (.record (.record off off) hole)), (.record off off), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 11 [(.record off (.record (.record off off) hole)), (.record off off), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 7 [(.record off (.record (.record off off) hole)), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 12 [(.record off (.record (.record off off) hole)), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [(.record off (.record (.record off off) hole)), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 13 [(.record off off), (.record off off), (.record off off), (.record off (.record (.record off off) hole))] [],
    row 14 [(.record off off), (.record off off), (.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [])],
    row 15 [(.record off off), (.record off off), (.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit onBit), (.record off off), (.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record onBit onBit), (.record off off), (.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 18 [(.record onBit onBit), (.record onBit onBit), (.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 19 [(.record onBit onBit), (.record onBit onBit), (.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 20 [(.record onBit onBit), (.record onBit onBit), (.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 21 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 22 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 23 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 24 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 25 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 26 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 27 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 28 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 29 [(.record off off)] []],
    [
    row 30 [off, off] []],
    [
    row 31 [(.record off (.record (.record off off) hole))] []]] := by rfl

theorem request_eq : request OgCopyParts.ifc OgCopyParts.own OgCopyParts.ph OgCopyParts.main_rows
    OgCopyParts.start OgCopyParts.result OgCopyParts.after := rfl

theorem verdict_type : validate11 OgCopyParts.g OgCopyParts.ifc OgCopyParts.own OgCopyParts.ph
    OgCopyParts.evidence 0 OgCopyParts.start OgCopyParts.main_rows OgCopyParts.result OgCopyParts.after = true :=
  OgCopyParts.verdict

end Core0.OgCopyParts.Contracts

namespace Core0.OgCopyPartsBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopyPartsBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), unitT, (.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 17),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 18)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 3 (0, []) []) 5),
    (.declare 2 6),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 7)),
    (.perform (.lastMut 3) 8),
    (.openRegion .block 9),
    (.openRegion .block 10),
    (.eval (.call 2 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (0, [.Fst])) 11)),
    (.fallTo 12),
    (.fallTo 13),
    (.perform (.watchMut 3 (0, []) []) 14),
    (.perform (.lastMut 3) 15),
    (.perform (.inspect (.copyInt (.Owner (2, [.Fst])))) 16),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopyPartsBad.evidence = [
    [
    row 1 [(.record off off), hole, (.record off off)] [],
    row 2 [(.record off off), hole, (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit onBit), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit onBit), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 6 [(.record onBit onBit), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 17 [(.record off off)] []],
    [
    row 18 [off, onBit] []]] := by rfl

theorem request_eq : request OgCopyPartsBad.ifc OgCopyPartsBad.own OgCopyPartsBad.ph OgCopyPartsBad.main_rows
    OgCopyPartsBad.start OgCopyPartsBad.result OgCopyPartsBad.after := rfl

theorem verdict_type : validate11 OgCopyPartsBad.g OgCopyPartsBad.ifc OgCopyPartsBad.own OgCopyPartsBad.ph
    OgCopyPartsBad.evidence 0 OgCopyPartsBad.start OgCopyPartsBad.main_rows OgCopyPartsBad.result OgCopyPartsBad.after = false :=
  OgCopyPartsBad.verdict

end Core0.OgCopyPartsBad.Contracts

namespace Core0.OgCopySelf.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCopySelf.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 6)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (0, [])) 4)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 5),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give)])
    [none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCopySelf.evidence = [
    [
    row 1 [(.record off off)] [],
    row 2 [(.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 6 [(.record off off)] []]] := by rfl

theorem request_eq : request OgCopySelf.ifc OgCopySelf.own OgCopySelf.ph OgCopySelf.main_rows
    OgCopySelf.start OgCopySelf.result OgCopySelf.after := rfl

theorem verdict_type : validate11 OgCopySelf.g OgCopySelf.ifc OgCopySelf.own OgCopySelf.ph
    OgCopySelf.evidence 0 OgCopySelf.start OgCopySelf.main_rows OgCopySelf.result OgCopySelf.after = false :=
  OgCopySelf.verdict

end Core0.OgCopySelf.Contracts
