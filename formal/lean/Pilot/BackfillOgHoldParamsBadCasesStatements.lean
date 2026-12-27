import Pilot.BackfillOgHoldParamsBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgHoldParamsBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHoldParamsBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 4),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT, intT, intT]), 8),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 19),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 25)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 []) 3)),
    (.eval (.atom (.copyInt (.Via 0 []))) .give),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 9),
    (.declare 1 10),
    (.declare 3 11),
    (.declare 2 12),
    (.borrow .Shared (.Via 0 []) 13),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (2, [])) 14)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 15)),
    (.endChild 16),
    (.fallTo 17)] ++
    [
    (.eval (.atom (.move (3, []))) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (0, [])) 22)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 23)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHoldParamsBad.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off, off, off] [],
    row 5 [off, off, off] [((.lOpen .block), [])],
    row 6 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 7 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 8 [off, off, off, off] [],
    row 9 [off, off, off, off] [((.lOpen .block), [])],
    row 10 [off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 11 [off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 12 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 13 [off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]],
    [
    row 19 [off] [],
    row 20 [off] [((.lOpen .block), [])],
    row 21 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 24 [off, onBit] []],
    [
    row 25 [off, off] []]] := by rfl

theorem request_eq : request OgHoldParamsBad.ifc OgHoldParamsBad.own OgHoldParamsBad.ph OgHoldParamsBad.main_rows
    OgHoldParamsBad.start OgHoldParamsBad.result OgHoldParamsBad.after := rfl

theorem verdict_type : validate11 OgHoldParamsBad.g OgHoldParamsBad.ifc OgHoldParamsBad.own OgHoldParamsBad.ph
    OgHoldParamsBad.evidence 0 OgHoldParamsBad.start OgHoldParamsBad.main_rows OgHoldParamsBad.result OgHoldParamsBad.after = false :=
  OgHoldParamsBad.verdict

end Core0.OgHoldParamsBad.Contracts

namespace Core0.OgIfBranch.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgIfBranch.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT intT))) [(.record intT (.record intT intT)), (.record intT (.record intT intT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT intT))) [intT, unitT, intT, intT, intT, intT, intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), intT, (.record intT (.record intT intT))]), 12),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, (.record intT (.record intT intT))]), 68),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 87),
    ((OgSpec.descriptor [] (.owned intT) []), 88),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 89),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 90),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 91),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 92)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Snd])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (2, [.Snd, .Fst])) 11)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 6 14),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 15)),
    (.declare 1 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 17))] ++
    [
    (.openRegion (.iter 17 17) 18),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.test 19 42)),
    (.openRegion .block 20),
    (.declare 7 21),
    (.declare 8 22),
    (.eval (.call 0 [(.lend (.Owner (6, [])))]) (.store (.Owner (8, [])) 23)),
    (.eval (.call 6 [(.lend (.Owner (8, [])))]) (.test 24 29)),
    (.openRegion .block 25),
    (.declare 3 26),
    (.eval (.atom (.copyInt (.Owner (8, [.Snd, .Fst])))) (.store (.Owner (3, [])) 27)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (7, [])) 28)),
    (.fallTo 36),
    (.openRegion .block 30),
    (.declare 4 31),
    (.eval (.atom (.move (8, [.Snd, .Snd]))) (.store (.Owner (4, [])) 32)),
    (.declare 9 33),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (9, [])) 34))] ++
    [
    (.eval (.atom (.move (4, []))) (.store (.Owner (9, [.Snd, .Snd])) 35)),
    (.eval (.atom (.move (9, []))) .give),
    (.eval (.atom (.copyInt (.Owner (7, [])))) (.test 37 40)),
    (.openRegion .block 38),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 39)),
    (.fallTo 40),
    (.fallTo 41),
    .continueLoop,
    (.fallTo 43),
    (.declare 5 44),
    (.eval (.call 7 [(.takeExpr (.call 5 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1 : Int)))]) (.test 45 48)),
    (.openRegion .block 46),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [])) 47)),
    (.fallTo 51),
    (.openRegion .block 49),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 50)),
    (.fallTo 51)] ++
    [
    (.declare 10 52),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 53),
    (.eval (.call 3 [(.lend (.Owner (5, []))), (.takeLiteral (.int (1 : Int)))]) (.test 54 57)),
    (.openRegion .block 55),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0 : Int)))]) (.store (.Owner (10, [])) 56)),
    (.fallTo 60),
    (.openRegion .block 58),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (10, [])) 59)),
    (.fallTo 60),
    (.eval (.atom (.copyInt (.Owner (10, [])))) (.test 61 64)),
    (.openRegion .block 62),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (10 : Int)))]) (.store (.Owner (1, [])) 63)),
    (.fallTo 64),
    (.declare 11 65),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (11, [])) 66)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (11, [.Snd, .Fst])) 67)),
    (.eval (.atom (.move (11, []))) .give)] ++
    [
    (.openRegion .block 69),
    (.declare 0 70),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 71)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 72)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5 : Int)))]) (.ignore 73)),
    (.declare 3 74),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 75)),
    (.eval (.call 6 [(.lend (.Owner (3, [])))]) (.test 76 81)),
    (.openRegion .block 77),
    (.declare 1 78),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd, .Fst])))) (.store (.Owner (1, [])) 79)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 80),
    (.fallTo 86),
    (.openRegion .block 82),
    (.declare 2 83),
    (.eval (.atom (.move (3, [.Snd, .Snd]))) (.store (.Owner (2, [])) 84)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 85)] ++
    [
    (.fallTo 86),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgIfBranch.evidence = [
    [
    row 1 [off, (.record off (.record off off)), (.record off (.record off off))] [],
    row 2 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 8 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 4 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 9 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 10 [off, (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 6 [off, (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 11 [off, (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 7 [off, (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 12 [off, off, hole, off, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [],
    row 13 [off, off, hole, off, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 14 [off, off, hole, off, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6)])],
    row 15 [off, off, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6)])],
    row 16 [off, off, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 17 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 18 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 19 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 42 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 20 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]] ++
    [
    row 43 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 21 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 44 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 22 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 45 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 48 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 23 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 46 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 49 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 24 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]] ++
    [
    row 29 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 47 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 50 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 25 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 30 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 51 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 26 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 31 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 52 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 27 [off, onBit, hole, onBit, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])]] ++
    [
    row 32 [off, onBit, hole, off, onBit, off, onBit, off, (.record onBit (.record onBit off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 53 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 28 [off, onBit, hole, onBit, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 33 [off, onBit, hole, off, onBit, off, onBit, off, (.record onBit (.record onBit off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 54 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 57 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 36 [off, onBit, hole, off, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 34 [off, onBit, hole, off, onBit, off, onBit, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 55 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 58 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]] ++
    [
    row 37 [off, onBit, hole, off, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 40 [off, onBit, hole, off, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 35 [off, onBit, hole, off, off, off, onBit, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 56 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 59 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 38 [off, onBit, hole, off, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 41 [off, onBit, hole, off, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 60 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 39 [off, onBit, hole, off, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7)]), ((.lOpen (.iter 17 17)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6)])],
    row 61 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]] ++
    [
    row 64 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 62 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 65 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 63 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 66 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])],
    row 67 [off, onBit, hole, off, off, onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), onBit, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 10), (.retireLocal 5), (.retireLocal 1), (.retireLocal 6)])]],
    [
    row 68 [off, off, off, (.record off (.record off off))] [],
    row 69 [off, off, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 70 [off, off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 71 [onBit, off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 72 [onBit, off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 73 [onBit, off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 74 [onBit, off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 75 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 76 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 81 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]] ++
    [
    row 77 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 82 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 78 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 83 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 79 [onBit, onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 84 [onBit, off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 80 [onBit, onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 85 [onBit, off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 86 [onBit, off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 86 [onBit, off, off, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])]],
    [
    row 87 [off, onBit] []],
    [
    row 88 [] []],
    [
    row 89 [off] []],
    [
    row 90 [(.record off (.record off off))] []],
    [
    row 91 [onBit, onBit] []],
    [
    row 92 [off, onBit] []]] := by rfl

theorem request_eq : request OgIfBranch.ifc OgIfBranch.own OgIfBranch.ph OgIfBranch.main_rows
    OgIfBranch.start OgIfBranch.result OgIfBranch.after := rfl

theorem verdict_type : validate11 OgIfBranch.g OgIfBranch.ifc OgIfBranch.own OgIfBranch.ph
    OgIfBranch.evidence 0 OgIfBranch.start OgIfBranch.main_rows OgIfBranch.result OgIfBranch.after = true :=
  OgIfBranch.verdict

end Core0.OgIfBranch.Contracts

namespace Core0.OgIfBranchBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgIfBranchBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned (.record intT (.record intT intT))) [(.record intT (.record intT intT)), (.record intT (.record intT intT)), intT]), 1),
    ((OgSpec.descriptor [] (.owned (.record intT (.record intT intT))) [intT, intT, unitT, intT, intT, intT, intT, (.record intT (.record intT intT)), intT, (.record intT (.record intT intT)), intT, (.record intT (.record intT intT))]), 14),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record intT intT))]), 68),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 83),
    ((OgSpec.descriptor [] (.owned intT) []), 84),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 85),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 86),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 87),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 88),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 89)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 1 [])), (.takeLiteral (.int (0 : Int)))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (2, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (2, [.Snd, .Snd])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (3, [])) 10)),
    (.declare 4 11),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (4, [])) 12)),
    (.eval (.call 7 [(.lend (.Owner (4, []))), (.lend (.Via 1 []))]) (.store (.Owner (3, [.Snd, .Fst])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17))] ++
    [
    (.perform (.watchMut 5 (0, []) []) 18),
    (.perform (.lastMut 5) 19),
    (.openRegion .block 20),
    (.declare 1 21),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 22)),
    (.openRegion .block 23),
    (.declare 5 24),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 25)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (5, [])) 26)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 27)),
    (.fallTo 28),
    (.fallTo 29),
    (.perform (.watchMut 5 (0, []) []) 30),
    (.declare 6 31),
    (.declare 7 32),
    (.declare 8 33),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (8, [])) 34))] ++
    [
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (7, [])) 35)),
    (.eval (.call 9 [(.lend (.Owner (7, [])))]) (.test 36 41)),
    (.openRegion .block 37),
    (.declare 3 38),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd, .Fst])))) (.store (.Owner (3, [])) 39)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (6, [])) 40)),
    (.fallTo 48),
    (.openRegion .block 42),
    (.declare 4 43),
    (.eval (.atom (.move (7, [.Snd, .Snd]))) (.store (.Owner (4, [])) 44)),
    (.declare 9 45),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (9, [])) 46)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (9, [.Snd, .Snd])) 47)),
    (.eval (.atom (.move (9, []))) .give),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.test 49 64)),
    (.openRegion .block 50),
    (.perform (.lastMut 5) 51)] ++
    [
    (.openRegion .block 52),
    (.declare 1 53),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [])) 54)),
    (.openRegion .block 55),
    (.declare 10 56),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (10, [])) 57)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (10, [])) 58)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (10, []))]) (.ignore 59)),
    (.fallTo 60),
    (.fallTo 61),
    (.perform (.watchMut 5 (0, []) []) 62),
    (.perform (.lastMut 5) 63),
    (.fallTo 64),
    (.perform (.lastMut 5) 65),
    (.declare 11 66),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (11, [])) 67)),
    (.eval (.atom (.move (11, []))) .give)] ++
    [
    (.openRegion .block 69),
    (.declare 2 70),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 71)),
    (.eval (.call 9 [(.lend (.Owner (2, [])))]) (.test 72 77)),
    (.openRegion .block 73),
    (.declare 0 74),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 75)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 76),
    (.fallTo 82),
    (.openRegion .block 78),
    (.declare 1 79),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 80)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 81),
    (.fallTo 82),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgIfBranchBad.evidence = [
    [
    row 1 [off, off, (.record off (.record off off)), (.record off (.record off off)), off] [],
    row 2 [off, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [])],
    row 3 [off, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [])],
    row 8 [off, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [])],
    row 4 [off, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 9 [off, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])],
    row 10 [off, off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 6 [off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])],
    row 11 [off, off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]] ++
    [
    row 7 [off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])],
    row 12 [off, off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 13 [off, off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 14 [off, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [],
    row 15 [off, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 16 [off, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])]),
    row 19 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 21 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 22 [onBit, onBit, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 23 [onBit, onBit, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 24 [onBit, onBit, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 25 [onBit, onBit, hole, off, off, onBit, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 26 [onBit, onBit, hole, off, off, onBit, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 27 [onBit, onBit, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 28 [onBit, onBit, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 29 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])]),
    row 31 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])]),
    row 32 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])]),
    row 33 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), off, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])])] ++
    [
    row 34 [onBit, off, hole, off, off, off, off, (.record off (.record off off)), onBit, (.record off (.record off off)), off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])])],
    [
    row 68 [off, off, (.record off (.record off off))] [],
    row 69 [off, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 70 [off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 71 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 72 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 77 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 73 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 78 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 74 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 79 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 75 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 80 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 76 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 81 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 82 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 82 [off, off, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 83 [off, onBit] []],
    [
    row 84 [] []],
    [
    row 85 [off] []],
    [
    row 86 [onBit] []],
    [
    row 87 [off, off] []],
    [
    row 88 [off, onBit] []],
    [
    row 89 [(.record off (.record off off))] []]] := by rfl

theorem request_eq : request OgIfBranchBad.ifc OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.main_rows
    OgIfBranchBad.start OgIfBranchBad.result OgIfBranchBad.after := rfl

theorem verdict_type : validate11 OgIfBranchBad.g OgIfBranchBad.ifc OgIfBranchBad.own OgIfBranchBad.ph
    OgIfBranchBad.evidence 0 OgIfBranchBad.start OgIfBranchBad.main_rows OgIfBranchBad.result OgIfBranchBad.after = false :=
  OgIfBranchBad.verdict

end Core0.OgIfBranchBad.Contracts

namespace Core0.OgIfKeepBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgIfKeepBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT intT))) [(.record intT (.record intT intT)), (.record intT (.record intT intT))]), 1),
    ((OgSpec.descriptor [] (.owned (.record intT (.record intT intT))) [intT, unitT, intT, intT, intT, intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT))]), 12),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record intT intT))]), 47),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 62),
    ((OgSpec.descriptor [] (.owned intT) []), 63),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 65),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 66)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Snd])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 5 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [.Snd, .Fst])) 11)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 4 14),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 15)),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17))] ++
    [
    (.perform (.watch 1 (0, []) []) 18),
    (.declare 5 19),
    (.declare 6 20),
    (.perform (.touch 1) 21),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (6, [])) 22)),
    (.eval (.call 6 [(.lend (.Owner (6, [])))]) (.test 23 28)),
    (.openRegion .block 24),
    (.declare 2 25),
    (.eval (.atom (.copyInt (.Owner (6, [.Snd, .Fst])))) (.store (.Owner (2, [])) 26)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (5, [])) 27)),
    (.fallTo 36),
    (.openRegion .block 29),
    (.declare 3 30),
    (.eval (.atom (.move (6, [.Snd, .Snd]))) (.store (.Owner (3, [])) 31)),
    (.declare 7 32),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (7, [])) 33)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (7, [.Snd, .Snd])) 34))] ++
    [
    (.perform (.last 1) 35),
    (.eval (.atom (.move (7, []))) .give),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 37 42)),
    (.openRegion .block 38),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.ignore 39)),
    (.perform (.touch 1) 40),
    (.perform (.last 1) 41),
    (.fallTo 42),
    (.perform (.last 1) 43),
    (.declare 8 44),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (8, [])) 45)),
    (.perform (.last 1) 46),
    (.eval (.atom (.move (8, []))) .give),
    (.openRegion .block 48),
    (.declare 2 49),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 50)),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.test 51 56))] ++
    [
    (.openRegion .block 52),
    (.declare 0 53),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 54)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 55),
    (.fallTo 61),
    (.openRegion .block 57),
    (.declare 1 58),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 59)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 60),
    (.fallTo 61),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgIfKeepBad.evidence = [
    [
    row 1 [off, (.record off (.record off off)), (.record off (.record off off))] [],
    row 2 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 8 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 4 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 9 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 10 [off, (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 6 [off, (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 11 [off, (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 7 [off, (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 12 [off, hole, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [],
    row 13 [off, hole, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 14 [off, hole, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)])],
    row 15 [off, hole, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)])],
    row 16 [off, hole, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 17 [onBit, hole, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 18 [onBit, hole, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 19 [onBit, hole, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 20 [onBit, hole, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 21 [onBit, hole, off, off, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 22 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 23 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 28 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 24 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 29 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 25 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 30 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 26 [onBit, hole, onBit, off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 31 [onBit, hole, off, onBit, onBit, off, (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 27 [onBit, hole, onBit, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 32 [onBit, hole, off, onBit, onBit, off, (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 36 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 33 [onBit, hole, off, onBit, onBit, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 37 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 42 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 34 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 38 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 43 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 35 [onBit, hole, off, off, onBit, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 44 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]] ++
    [
    row 45 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 46 [onBit, hole, off, off, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]],
    [
    row 47 [off, off, (.record off (.record off off))] [],
    row 48 [off, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 49 [off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 50 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 51 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 56 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 52 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 57 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 53 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 58 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 54 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 59 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 55 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 60 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 61 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 61 [off, off, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 62 [off] []],
    [
    row 63 [] []],
    [
    row 64 [onBit, onBit] []],
    [
    row 65 [(.record off (.record off off))] []],
    [
    row 66 [off] []]] := by rfl

theorem request_eq : request OgIfKeepBad.ifc OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.main_rows
    OgIfKeepBad.start OgIfKeepBad.result OgIfKeepBad.after := rfl

theorem verdict_type : validate11 OgIfKeepBad.g OgIfKeepBad.ifc OgIfKeepBad.own OgIfKeepBad.ph
    OgIfKeepBad.evidence 0 OgIfKeepBad.start OgIfKeepBad.main_rows OgIfKeepBad.result OgIfKeepBad.after = false :=
  OgIfKeepBad.verdict

end Core0.OgIfKeepBad.Contracts

namespace Core0.OgInstance.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgInstance.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT), unitT, intT, intT, (.record intT intT), intT, intT]), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned (.record intT intT)) [(.record intT intT)]), 27),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.view .Shared intT (.default false)) []), 32),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT]), 34),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned (.record intT intT)) [(.record intT intT)]), 47),
    ((OgSpec.descriptor [] (.owned intT) []), 52),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 53),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 54),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 55)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 7 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (7, [])) 4)),
    (.declare 0 5),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd])) 7)),
    (.declare 1 8),
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 9)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.bindView 10)),
    (.endChild 11),
    (.fallTo 12),
    (.declare 3 13),
    (.declare 4 14),
    (.declare 5 15),
    (.declare 6 16),
    (.borrow .Shared (.Owner (1, [])) 17)] ++
    [
    (.openRegion .block 18),
    (.eval (.call 5 []) (.store (.Owner (3, [])) 19)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 20)),
    (.eval (.call 3 [(.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 21)),
    (.eval (.call 4 [(.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int))))]) (.store (.Owner (5, [])) 22)),
    (.eval (.atom (.copyInt (.Owner (5, [.Fst])))) (.store (.Owner (6, [])) 23)),
    (.perform (.inspect (.copyInt (.Owner (7, [])))) 24),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 25),
    (.perform (.inspect (.copyInt (.Owner (6, [])))) 26),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 28),
    (.declare 1 29),
    (.eval (.atom (.move (0, [.Snd]))) (.store (.Owner (1, [.Fst])) 30)),
    (.eval (.atom (.move (0, [.Fst]))) (.store (.Owner (1, [.Snd])) 31)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 33),
    (.returnView 0 [.Fst])] ++
    [
    (.openRegion .block 35),
    (.declare 3 36),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 37)),
    (.declare 1 38),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 39)),
    (.openRegion (.iter 39 39) 40),
    (.eval (.call 7 [(.lend (.Via 0 []))]) (.test 41 45)),
    (.openRegion .block 42),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 43)),
    (.fallTo 44),
    .continueLoop,
    (.fallTo 46),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 48),
    (.declare 1 49),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (1, [.Fst])) 50)),
    (.eval (.atom (.copyInt (.Owner (0, [.Fst])))) (.store (.Owner (1, [.Snd])) 51))] ++
    [
    (.eval (.atom (.move (1, []))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgInstance.evidence = [
    [
    row 1 [(.record off off), (.record off off), hole, off, off, (.record off off), off, off] [],
    row 2 [(.record off off), (.record off off), hole, off, off, (.record off off), off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), (.record off off), hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 4 [(.record off off), (.record off off), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 7)])],
    row 5 [(.record off off), (.record off off), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 7)])],
    row 6 [(.record onBit off), (.record off off), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 7)])],
    row 7 [(.record onBit onBit), (.record off off), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 7)])],
    row 8 [(.record onBit onBit), (.record off off), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 9 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 10 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]] ++
    [
    row 10 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lChild .Shared (.loc (1, [.Snd])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 11 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 12 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 13 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 14 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 15 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 16 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 17 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 18 [(.record off off), (.record onBit onBit), hole, off, off, (.record off off), off, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 19 [(.record off off), (.record onBit onBit), hole, onBit, off, (.record off off), off, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]] ++
    [
    row 20 [(.record off off), (.record onBit onBit), hole, onBit, off, (.record off off), off, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 21 [(.record off off), (.record onBit onBit), hole, onBit, onBit, (.record off off), off, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 22 [(.record off off), (.record onBit onBit), hole, onBit, onBit, (.record onBit onBit), off, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 23 [(.record off off), (.record onBit onBit), hole, onBit, onBit, (.record onBit onBit), onBit, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 24 [(.record off off), (.record onBit onBit), hole, onBit, onBit, (.record onBit onBit), onBit, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 25 [(.record off off), (.record onBit onBit), hole, onBit, onBit, (.record onBit onBit), onBit, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])],
    row 26 [(.record off off), (.record onBit onBit), hole, onBit, onBit, (.record onBit onBit), onBit, onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 7)])]],
    [
    row 27 [(.record onBit onBit), (.record off off)] [],
    row 28 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [])],
    row 29 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 30 [(.record onBit off), (.record onBit off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 31 [(.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 32 [(.record off off)] [],
    row 33 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 34 [off, off, hole, off] [],
    row 35 [off, off, hole, off] [((.lOpen .block), [])],
    row 36 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 37 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 38 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 39 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 40 [off, onBit, hole, onBit] [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 41 [off, onBit, hole, onBit] [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 45 [off, onBit, hole, onBit] [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 42 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 46 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 43 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 44 [off, onBit, hole, onBit] [((.lOpen (.iter 39 39)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 47 [(.record onBit onBit), (.record off off)] [],
    row 48 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [])],
    row 49 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 50 [(.record onBit onBit), (.record onBit off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 51 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 52 [] []],
    [
    row 53 [off, onBit] []],
    [
    row 54 [off] []],
    [
    row 55 [off, onBit] []]] := by rfl

theorem request_eq : request OgInstance.ifc OgInstance.own OgInstance.ph OgInstance.main_rows
    OgInstance.start OgInstance.result OgInstance.after := rfl

theorem verdict_type : validate11 OgInstance.g OgInstance.ifc OgInstance.own OgInstance.ph
    OgInstance.evidence 0 OgInstance.start OgInstance.main_rows OgInstance.result OgInstance.after = true :=
  OgInstance.verdict

end Core0.OgInstance.Contracts

namespace Core0.OgInstanceBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgInstanceBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned (.record intT intT)) [(.record intT intT), (.record intT intT)]), 9),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned (.record intT intT)) [(.record intT intT)]), 15),
    ((OgSpec.descriptor [] (.owned intT) []), 20)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst])) 4)),
    (.eval (.call 3 []) (.store (.Owner (0, [.Snd])) 5)),
    (.declare 1 6),
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 7)),
    (.perform (.inspect (.copyInt (.Owner (1, [.Fst])))) 8),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 10),
    (.declare 1 11),
    (.eval (.call 2 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.call 2 [(.takeMove (0, []))]) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 1 17)] ++
    [
    (.eval (.atom (.move (0, [.Snd]))) (.store (.Owner (1, [.Fst])) 18)),
    (.eval (.atom (.move (0, [.Fst]))) (.store (.Owner (1, [.Snd])) 19)),
    (.eval (.atom (.move (1, []))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgInstanceBad.evidence = [
    [
    row 1 [(.record off off), (.record off off)] [],
    row 2 [(.record off off), (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [(.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [(.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 9 [(.record onBit onBit), (.record off off), (.record off off)] [],
    row 10 [(.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 11 [(.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 12 [(.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 13 [(.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 15 [(.record onBit onBit), (.record off off)] [],
    row 16 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [])],
    row 17 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 18 [(.record onBit off), (.record onBit off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 19 [(.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 20 [] []]] := by rfl

theorem request_eq : request OgInstanceBad.ifc OgInstanceBad.own OgInstanceBad.ph OgInstanceBad.main_rows
    OgInstanceBad.start OgInstanceBad.result OgInstanceBad.after := rfl

theorem verdict_type : validate11 OgInstanceBad.g OgInstanceBad.ifc OgInstanceBad.own OgInstanceBad.ph
    OgInstanceBad.evidence 0 OgInstanceBad.start OgInstanceBad.main_rows OgInstanceBad.result OgInstanceBad.after = false :=
  OgInstanceBad.verdict

end Core0.OgInstanceBad.Contracts
