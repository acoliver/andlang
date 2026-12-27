import Pilot.BackfillOgPrintHoldBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgPrintHoldBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPrintHoldBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 6),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 15),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 16),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 17),
    ((OgSpec.descriptor [] (.owned intT) []), 18)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 0 8),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 9)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 10),
    (.borrow .Shared (.Owner (0, [])) 11),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.endChild 13),
    (.fallTo 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPrintHoldBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off] [],
    row 7 [off] [((.lOpen .block), [])],
    row 8 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 15 [off] []],
    [
    row 16 [off] []],
    [
    row 17 [onBit] []],
    [
    row 18 [] []]] := by rfl

theorem request_eq : request OgPrintHoldBad.ifc OgPrintHoldBad.own OgPrintHoldBad.ph OgPrintHoldBad.main_rows
    OgPrintHoldBad.start OgPrintHoldBad.result OgPrintHoldBad.after := rfl

theorem verdict_type : validate11 OgPrintHoldBad.g OgPrintHoldBad.ifc OgPrintHoldBad.own OgPrintHoldBad.ph
    OgPrintHoldBad.evidence 0 OgPrintHoldBad.start OgPrintHoldBad.main_rows OgPrintHoldBad.result OgPrintHoldBad.after = false :=
  OgPrintHoldBad.verdict

end Core0.OgPrintHoldBad.Contracts

namespace Core0.OgQuestion.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgQuestion.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT intT))) [(.record intT (.record intT intT))]), 1),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned (.record intT (.record intT intT))) [intT, intT, intT, (.record intT (.record intT intT)), intT, intT, intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT))]), 13),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record intT intT))]), 52),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 67),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 68),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 69),
    ((OgSpec.descriptor [] (.owned intT) []), 70),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 72)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (0 : Int)))]) (.test 4 8)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 5 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [.Snd, .Fst])) 7)),
    (.fallTo 12),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 6 []) (.store (.Owner (1, [.Snd, .Snd])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 14),
    (.declare 4 15),
    (.declare 9 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (9, [])) 17))] ++
    [
    (.eval (.call 7 [(.lend (.Owner (9, [])))]) (.test 18 23)),
    (.openRegion .block 19),
    (.declare 2 20),
    (.eval (.atom (.copyInt (.Owner (9, [.Snd, .Fst])))) (.store (.Owner (2, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [])) 22)),
    (.fallTo 30),
    (.openRegion .block 24),
    (.declare 3 25),
    (.eval (.atom (.move (9, [.Snd, .Snd]))) (.store (.Owner (3, [])) 26)),
    (.declare 10 27),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (10, [])) 28)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (10, [.Snd, .Snd])) 29)),
    (.eval (.atom (.move (10, []))) .give),
    (.declare 5 31),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 32)),
    (.declare 8 33),
    (.declare 11 34)] ++
    [
    (.eval (.atom (.move (5, []))) (.store (.Owner (11, [])) 35)),
    (.eval (.call 7 [(.lend (.Owner (11, [])))]) (.test 36 41)),
    (.openRegion .block 37),
    (.declare 6 38),
    (.eval (.atom (.copyInt (.Owner (11, [.Snd, .Fst])))) (.store (.Owner (6, [])) 39)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (8, [])) 40)),
    (.fallTo 48),
    (.openRegion .block 42),
    (.declare 7 43),
    (.eval (.atom (.move (11, [.Snd, .Snd]))) (.store (.Owner (7, [])) 44)),
    (.declare 12 45),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (12, [])) 46)),
    (.eval (.atom (.move (7, []))) (.store (.Owner (12, [.Snd, .Snd])) 47)),
    (.eval (.atom (.move (12, []))) .give),
    (.declare 13 49),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (13, [])) 50)),
    (.eval (.call 8 [(.lend (.Owner (4, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (13, [.Snd, .Fst])) 51))] ++
    [
    (.eval (.atom (.move (13, []))) .give),
    (.openRegion .block 53),
    (.declare 2 54),
    (.eval (.call 1 [(.takeExpr (.call 6 [])), (.takeExpr (.call 6 []))]) (.store (.Owner (2, [])) 55)),
    (.eval (.call 7 [(.lend (.Owner (2, [])))]) (.test 56 61)),
    (.openRegion .block 57),
    (.declare 0 58),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 59)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 60),
    (.fallTo 66),
    (.openRegion .block 62),
    (.declare 1 63),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 64)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 65),
    (.fallTo 66),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgQuestion.evidence = [
    [
    row 1 [off, (.record off (.record off off))] [],
    row 2 [off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 11 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 12 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 13 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [],
    row 14 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 15 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)])],
    row 16 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 17 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 18 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 23 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 19 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 24 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 20 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])]] ++
    [
    row 25 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 21 [onBit, onBit, onBit, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 26 [onBit, onBit, off, onBit, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 22 [onBit, onBit, onBit, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 27 [onBit, onBit, off, onBit, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 30 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 28 [onBit, onBit, off, onBit, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 31 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 29 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 4)])],
    row 32 [onBit, onBit, off, off, onBit, (.record onBit (.record onBit onBit)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]] ++
    [
    row 33 [onBit, onBit, off, off, onBit, (.record onBit (.record onBit onBit)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 34 [onBit, onBit, off, off, onBit, (.record onBit (.record onBit onBit)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 35 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 36 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 41 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 37 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 42 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 38 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 43 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 39 [onBit, onBit, off, off, onBit, (.record off (.record off off)), onBit, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]] ++
    [
    row 44 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 40 [onBit, onBit, off, off, onBit, (.record off (.record off off)), onBit, off, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 45 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 48 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 46 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, onBit, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 49 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 47 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 50 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])],
    row 51 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 11), (.retireLocal 8), (.retireLocal 5), (.retireLocal 9), (.retireLocal 4)])]],
    [
    row 52 [off, off, (.record off (.record off off))] [],
    row 53 [off, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 54 [off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 55 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 56 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 61 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 57 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 62 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 58 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 63 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 59 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 64 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 60 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 65 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 66 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 66 [off, off, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 67 [off] []],
    [
    row 68 [onBit, onBit] []],
    [
    row 69 [onBit] []],
    [
    row 70 [] []],
    [
    row 71 [(.record off (.record off off))] []],
    [
    row 72 [off, off] []]] := by rfl

theorem request_eq : request OgQuestion.ifc OgQuestion.own OgQuestion.ph OgQuestion.main_rows
    OgQuestion.start OgQuestion.result OgQuestion.after := rfl

theorem verdict_type : validate11 OgQuestion.g OgQuestion.ifc OgQuestion.own OgQuestion.ph
    OgQuestion.evidence 0 OgQuestion.start OgQuestion.main_rows OgQuestion.result OgQuestion.after = true :=
  OgQuestion.verdict

end Core0.OgQuestion.Contracts

namespace Core0.OgQuestionBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgQuestionBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned (.record intT (.record intT intT))) [(.record intT (.record intT intT)), unitT, intT, intT, intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT))]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record intT intT))]), 33),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 48)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (1 : Int)) (.int (0 : Int)))))) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 5 (0, []) []) 5),
    (.declare 4 6),
    (.declare 5 7),
    (.eval (.atom (.move (0, []))) (.store (.Owner (5, [])) 8)),
    (.eval (.call 2 [(.lend (.Owner (5, [])))]) (.test 9 14)),
    (.openRegion .block 10),
    (.declare 2 11),
    (.eval (.atom (.copyInt (.Owner (5, [.Snd, .Fst])))) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [])) 13)),
    (.fallTo 21),
    (.openRegion .block 15),
    (.declare 3 16),
    (.eval (.atom (.move (5, [.Snd, .Snd]))) (.store (.Owner (3, [])) 17))] ++
    [
    (.declare 6 18),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (6, [])) 19)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (6, [.Snd, .Snd])) 20)),
    (.eval (.atom (.move (6, []))) .give),
    (.perform (.lastMut 5) 22),
    (.openRegion .block 23),
    (.openRegion .block 24),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (2 : Int)) (.int (0 : Int)))))) (.store (.Owner (0, [])) 25)),
    (.fallTo 26),
    (.fallTo 27),
    (.perform (.watchMut 5 (0, []) []) 28),
    (.perform (.lastMut 5) 29),
    (.declare 7 30),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (7, [])) 31)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (7, [.Snd, .Fst])) 32)),
    (.eval (.atom (.move (7, []))) .give),
    (.openRegion .block 34)] ++
    [
    (.declare 2 35),
    (.eval (.call 0 []) (.store (.Owner (2, [])) 36)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.test 37 42)),
    (.openRegion .block 38),
    (.declare 0 39),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 40)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 41),
    (.fallTo 47),
    (.openRegion .block 43),
    (.declare 1 44),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 45)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 46),
    (.fallTo 47),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgQuestionBad.evidence = [
    [
    row 1 [(.record off (.record off off)), hole, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [],
    row 2 [(.record off (.record off off)), hole, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off)), hole, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record onBit onBit)), hole, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record onBit onBit)), hole, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])]),
    row 6 [(.record onBit (.record onBit onBit)), hole, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])]),
    row 7 [(.record onBit (.record onBit onBit)), hole, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0)])] (([], []), [(.mk 5 (0, []) [])])],
    [
    row 33 [off, off, (.record off (.record off off))] [],
    row 34 [off, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 35 [off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 36 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 37 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 42 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 38 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 43 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 39 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 44 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 40 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 45 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 41 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 46 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 47 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 47 [off, off, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 48 [(.record off (.record off off))] []]] := by rfl

theorem request_eq : request OgQuestionBad.ifc OgQuestionBad.own OgQuestionBad.ph OgQuestionBad.main_rows
    OgQuestionBad.start OgQuestionBad.result OgQuestionBad.after := rfl

theorem verdict_type : validate11 OgQuestionBad.g OgQuestionBad.ifc OgQuestionBad.own OgQuestionBad.ph
    OgQuestionBad.evidence 0 OgQuestionBad.start OgQuestionBad.main_rows OgQuestionBad.result OgQuestionBad.after = false :=
  OgQuestionBad.verdict

end Core0.OgQuestionBad.Contracts

namespace Core0.OgQuestionTwiceBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgQuestionTwiceBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT intT))) [(.record intT (.record intT intT))]), 1),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned (.record intT (.record intT intT))) [intT, intT, intT, (.record intT (.record intT intT)), intT, intT, intT, intT, intT, intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT (.record intT intT)), intT]), 13),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record intT intT))]), 70),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 85),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 86),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 87),
    ((OgSpec.descriptor [] (.owned intT) []), 88),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 89),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 90)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (0 : Int)))]) (.test 4 8)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 5 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [.Snd, .Fst])) 7)),
    (.fallTo 12),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 6 []) (.store (.Owner (1, [.Snd, .Snd])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 14),
    (.declare 4 15),
    (.declare 12 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (12, [])) 17))] ++
    [
    (.eval (.call 7 [(.lend (.Owner (12, [])))]) (.test 18 23)),
    (.openRegion .block 19),
    (.declare 2 20),
    (.eval (.atom (.copyInt (.Owner (12, [.Snd, .Fst])))) (.store (.Owner (2, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (4, [])) 22)),
    (.fallTo 30),
    (.openRegion .block 24),
    (.declare 3 25),
    (.eval (.atom (.move (12, [.Snd, .Snd]))) (.store (.Owner (3, [])) 26)),
    (.declare 13 27),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (13, [])) 28)),
    (.eval (.atom (.move (3, []))) (.store (.Owner (13, [.Snd, .Snd])) 29)),
    (.eval (.atom (.move (13, []))) .give),
    (.declare 5 31),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 32)),
    (.declare 8 33),
    (.declare 14 34)] ++
    [
    (.eval (.atom (.move (5, []))) (.store (.Owner (14, [])) 35)),
    (.eval (.call 7 [(.lend (.Owner (14, [])))]) (.test 36 41)),
    (.openRegion .block 37),
    (.declare 6 38),
    (.eval (.atom (.copyInt (.Owner (14, [.Snd, .Fst])))) (.store (.Owner (6, [])) 39)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (8, [])) 40)),
    (.fallTo 48),
    (.openRegion .block 42),
    (.declare 7 43),
    (.eval (.atom (.move (14, [.Snd, .Snd]))) (.store (.Owner (7, [])) 44)),
    (.declare 15 45),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (15, [])) 46)),
    (.eval (.atom (.move (7, []))) (.store (.Owner (15, [.Snd, .Snd])) 47)),
    (.eval (.atom (.move (15, []))) .give),
    (.declare 11 49),
    (.declare 16 50),
    (.eval (.atom (.move (5, []))) (.store (.Owner (16, [])) 51))] ++
    [
    (.eval (.call 7 [(.lend (.Owner (16, [])))]) (.test 52 57)),
    (.openRegion .block 53),
    (.declare 9 54),
    (.eval (.atom (.copyInt (.Owner (16, [.Snd, .Fst])))) (.store (.Owner (9, [])) 55)),
    (.eval (.atom (.copyInt (.Owner (9, [])))) (.store (.Owner (11, [])) 56)),
    (.fallTo 64),
    (.openRegion .block 58),
    (.declare 10 59),
    (.eval (.atom (.move (16, [.Snd, .Snd]))) (.store (.Owner (10, [])) 60)),
    (.declare 17 61),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (17, [])) 62)),
    (.eval (.atom (.move (10, []))) (.store (.Owner (17, [.Snd, .Snd])) 63)),
    (.eval (.atom (.move (17, []))) .give),
    (.declare 18 65),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (18, [])) 66)),
    (.declare 19 67),
    (.eval (.call 8 [(.lend (.Owner (4, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (19, [])) 68))] ++
    [
    (.eval (.call 8 [(.lend (.Owner (19, []))), (.lend (.Owner (11, [])))]) (.store (.Owner (18, [.Snd, .Fst])) 69)),
    (.eval (.atom (.move (18, []))) .give),
    (.openRegion .block 71),
    (.declare 2 72),
    (.eval (.call 1 [(.takeExpr (.call 6 [])), (.takeExpr (.call 6 []))]) (.store (.Owner (2, [])) 73)),
    (.eval (.call 7 [(.lend (.Owner (2, [])))]) (.test 74 79)),
    (.openRegion .block 75),
    (.declare 0 76),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd, .Fst])))) (.store (.Owner (0, [])) 77)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 78),
    (.fallTo 84),
    (.openRegion .block 80),
    (.declare 1 81),
    (.eval (.atom (.move (2, [.Snd, .Snd]))) (.store (.Owner (1, [])) 82)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 83),
    (.fallTo 84),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgQuestionTwiceBad.evidence = [
    [
    row 1 [off, (.record off (.record off off))] [],
    row 2 [off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 11 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 12 [off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 13 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [],
    row 14 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [])],
    row 15 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 16 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 17 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 18 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 23 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 19 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 24 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 20 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])]] ++
    [
    row 25 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 21 [onBit, onBit, onBit, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 26 [onBit, onBit, off, onBit, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 22 [onBit, onBit, onBit, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 27 [onBit, onBit, off, onBit, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 30 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 28 [onBit, onBit, off, onBit, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 31 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 29 [onBit, onBit, off, off, off, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 12), (.retireLocal 4)])],
    row 32 [onBit, onBit, off, off, onBit, (.record onBit (.record onBit onBit)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]] ++
    [
    row 33 [onBit, onBit, off, off, onBit, (.record onBit (.record onBit onBit)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 34 [onBit, onBit, off, off, onBit, (.record onBit (.record onBit onBit)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 35 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 36 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 41 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 37 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 42 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 38 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 43 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 39 [onBit, onBit, off, off, onBit, (.record off (.record off off)), onBit, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]] ++
    [
    row 44 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, onBit, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 40 [onBit, onBit, off, off, onBit, (.record off (.record off off)), onBit, off, onBit, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 45 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, onBit, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 15), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 48 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, onBit, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 46 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, onBit, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 15), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 49 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, onBit, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 47 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, off, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 15), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])],
    row 50 [onBit, onBit, off, off, onBit, (.record off (.record off off)), off, off, onBit, off, off, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 16), (.retireLocal 11), (.retireLocal 14), (.retireLocal 8), (.retireLocal 5), (.retireLocal 12), (.retireLocal 4)])]],
    [
    row 70 [off, off, (.record off (.record off off))] [],
    row 71 [off, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 72 [off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 73 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 74 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 79 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 75 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 80 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 76 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 81 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 77 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 82 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 78 [onBit, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 0)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 83 [off, onBit, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 84 [off, off, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2)])],
    row 84 [off, off, (.record onBit (.record onBit off))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 85 [off] []],
    [
    row 86 [onBit, onBit] []],
    [
    row 87 [onBit] []],
    [
    row 88 [] []],
    [
    row 89 [(.record off (.record off off))] []],
    [
    row 90 [off, off] []]] := by rfl

theorem request_eq : request OgQuestionTwiceBad.ifc OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.main_rows
    OgQuestionTwiceBad.start OgQuestionTwiceBad.result OgQuestionTwiceBad.after := rfl

theorem verdict_type : validate11 OgQuestionTwiceBad.g OgQuestionTwiceBad.ifc OgQuestionTwiceBad.own OgQuestionTwiceBad.ph
    OgQuestionTwiceBad.evidence 0 OgQuestionTwiceBad.start OgQuestionTwiceBad.main_rows OgQuestionTwiceBad.result OgQuestionTwiceBad.after = false :=
  OgQuestionTwiceBad.verdict

end Core0.OgQuestionTwiceBad.Contracts

namespace Core0.OgReceiverLater.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgReceiverLater.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT intT)), intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT))), (.byBorrow, intT)] (.owned intT) [(.record intT intT)]), 15),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT))), (.byBorrow, intT), (.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned unitT) []), 19),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT))), (.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) [(.record intT intT), intT]), 25),
    ((OgSpec.descriptor [] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 39),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 40),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 41),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 42),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 43)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 4)),
    (.declare 0 5),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Snd, .Fst])) 7)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd, .Snd])) 8)),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.record (.int (3 : Int)) (.int (4 : Int))))]) (.ignore 9)),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 11)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 12)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 13),
    (.eval (.call 6 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 14)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 16),
    (.declare 2 17)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) .give),
    (.openRegion .block 20),
    (.eval (.call 8 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 7 [(.lend (.Via 3 [])), (.lend (.Via 2 [.Snd]))]))]) (.store (.Via 0 [.Snd, .Snd]) 21)),
    (.eval (.call 9 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 6 [(.lend (.Via 1 []))]))]) (.ignore 22)),
    (.perform (.inspect (.copyInt (.Via 1 []))) 23),
    (.perform (.inspect (.copyInt (.Via 3 []))) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 26),
    (.declare 3 27),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (3, [])) 28)),
    (.declare 4 29),
    (.borrow .Shared (.Via 1 []) 30),
    (.borrow .Shared (.Owner (3, [])) 31),
    (.eval (.call 1 [(.lend (.Via 2 [])), (.lend (.Via 4 []))]) (.store (.Owner (4, [])) 32)),
    (.eval (.call 2 [(.lend (.Via 2 [])), (.lend (.Via 3 [])), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 33)),
    (.endChild 34)] ++
    [
    (.fallTo 35),
    (.endChild 36),
    (.fallTo 37),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgReceiverLater.evidence = [
    [
    row 1 [(.record off (.record off off)), off, off] [],
    row 2 [(.record off (.record off off)), off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off)), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [(.record off (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 6 [(.record onBit (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 7 [(.record onBit (.record onBit off)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 8 [(.record onBit (.record onBit onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 9 [(.record onBit (.record onBit onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 10 [(.record onBit (.record onBit onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]] ++
    [
    row 11 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 12 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 13 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 14 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]],
    [
    row 15 [(.record off (.record off off)), off, (.record off off)] [],
    row 16 [(.record off (.record off off)), off, (.record off off)] [((.lOpen .block), [])],
    row 17 [(.record off (.record off off)), off, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 18 [(.record off (.record off off)), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 19 [(.record off (.record off off)), off, (.record off off), off] [],
    row 20 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 21 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 22 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 23 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 24 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])]],
    [
    row 25 [(.record off (.record off off)), off, off, (.record off off), off] [],
    row 26 [(.record off (.record off off)), off, off, (.record off off), off] [((.lOpen .block), [])],
    row 27 [(.record off (.record off off)), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 28 [(.record off (.record off off)), off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 29 [(.record off (.record off off)), off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 30 [(.record off (.record off off)), off, off, (.record onBit onBit), off] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 31 [(.record off (.record off off)), off, off, (.record onBit onBit), off] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 32 [(.record off (.record off off)), off, off, (.record onBit onBit), onBit] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 33 [(.record off (.record off off)), off, off, (.record onBit onBit), onBit] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 34 [(.record off (.record off off)), off, off, (.record onBit onBit), onBit] [(.lHidden, []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]] ++
    [
    row 35 [(.record off (.record off off)), off, off, (.record onBit onBit), onBit] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 36 [(.record off (.record off off)), off, off, (.record onBit onBit), onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 37 [(.record off (.record off off)), off, off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 38 [] []],
    [
    row 39 [off, (.record onBit onBit)] []],
    [
    row 40 [off] []],
    [
    row 41 [off, off] []],
    [
    row 42 [off, onBit] []],
    [
    row 43 [off, onBit] []]] := by rfl

theorem request_eq : request OgReceiverLater.ifc OgReceiverLater.own OgReceiverLater.ph OgReceiverLater.main_rows
    OgReceiverLater.start OgReceiverLater.result OgReceiverLater.after := rfl

theorem verdict_type : validate11 OgReceiverLater.g OgReceiverLater.ifc OgReceiverLater.own OgReceiverLater.ph
    OgReceiverLater.evidence 0 OgReceiverLater.start OgReceiverLater.main_rows OgReceiverLater.result OgReceiverLater.after = true :=
  OgReceiverLater.verdict

end Core0.OgReceiverLater.Contracts

namespace Core0.OgReceiverLaterBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgReceiverLaterBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT intT)), intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT))), (.byBorrow, intT)] (.owned intT) [(.record intT intT)]), 15),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT))), (.byBorrow, intT), (.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned unitT) []), 19),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT))), (.byMut, (.record intT intT))] (.owned intT) [intT]), 25),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT))), (.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) [(.record intT intT), (.record intT intT), intT]), 30),
    ((OgSpec.descriptor [] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 49),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 50)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 4)),
    (.declare 0 5),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd, .Fst])) 7)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd, .Snd])) 8)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.record (.int (3 : Int)) (.int (4 : Int))))]) (.ignore 9)),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 11)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 12)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 13),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 14)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 16),
    (.declare 2 17)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) .give),
    (.openRegion .block 20),
    (.eval (.call 9 [(.lend (.Via 0 [.Snd, .Snd])), (.takeExpr (.call 8 [(.lend (.Via 3 [])), (.lend (.Via 2 [.Snd]))]))]) (.store (.Via 0 [.Snd, .Snd]) 21)),
    (.eval (.call 10 [(.lend (.Via 0 [.Snd, .Fst])), (.takeExpr (.call 7 [(.lend (.Via 1 []))]))]) (.ignore 22)),
    (.perform (.inspect (.copyInt (.Via 1 []))) 23),
    (.perform (.inspect (.copyInt (.Via 3 []))) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 26),
    (.eval (.call 9 [(.lend (.Via 1 [.Snd])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 1 [.Snd]) 27)),
    (.declare 2 28),
    (.eval (.call 8 [(.lend (.Via 1 [.Snd])), (.lend (.Via 0 [.Snd, .Snd]))]) (.store (.Owner (2, [])) 29)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 31),
    (.declare 3 32),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (3, [])) 33)),
    (.declare 4 34)] ++
    [
    (.eval (.atom (.move (3, []))) (.store (.Owner (4, [])) 35)),
    (.declare 5 36),
    (.borrow .Shared (.Via 1 []) 37),
    (.borrow .Shared (.Owner (4, [])) 38),
    (.eval (.call 3 [(.lend (.Via 2 [])), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 39)),
    (.eval (.call 2 [(.lend (.Via 2 [])), (.lend (.Via 3 [])), (.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.ignore 40)),
    (.endChild 41),
    (.fallTo 42),
    (.endChild 43),
    (.fallTo 44),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgReceiverLaterBad.evidence = [
    [
    row 1 [(.record off (.record off off)), off, off] [],
    row 2 [(.record off (.record off off)), off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off)), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [(.record off (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 6 [(.record onBit (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 7 [(.record onBit (.record onBit off)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 8 [(.record onBit (.record onBit onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 9 [(.record onBit (.record onBit onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 1)])],
    row 10 [(.record onBit (.record onBit onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]] ++
    [
    row 11 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 12 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 13 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])],
    row 14 [(.record onBit (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 1)])]],
    [
    row 15 [(.record off (.record off off)), off, (.record off off)] [],
    row 16 [(.record off (.record off off)), off, (.record off off)] [((.lOpen .block), [])],
    row 17 [(.record off (.record off off)), off, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 18 [(.record off (.record off off)), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 19 [(.record off (.record off off)), off, (.record off off), off] [],
    row 20 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 21 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 22 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 23 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])],
    row 24 [(.record off (.record off off)), off, (.record off off), off] [((.lOpen .block), [])]],
    [
    row 25 [(.record off (.record off off)), (.record off off), off] [],
    row 26 [(.record off (.record off off)), (.record off off), off] [((.lOpen .block), [])],
    row 27 [(.record off (.record off off)), (.record off off), off] [((.lOpen .block), [])],
    row 28 [(.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 29 [(.record off (.record off off)), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 30 [(.record off (.record off off)), off, off, (.record off off), (.record off off), off] [],
    row 31 [(.record off (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 32 [(.record off (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 33 [(.record off (.record off off)), off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 34 [(.record off (.record off off)), off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 35 [(.record off (.record off off)), off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 36 [(.record off (.record off off)), off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 37 [(.record off (.record off off)), off, off, (.record off off), (.record onBit onBit), off] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 38 [(.record off (.record off off)), off, off, (.record off off), (.record onBit onBit), off] [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]],
    [
    row 45 [] []],
    [
    row 46 [off, (.record onBit onBit)] []],
    [
    row 47 [off] []],
    [
    row 48 [off, off] []],
    [
    row 49 [off, onBit] []],
    [
    row 50 [off, onBit] []]] := by rfl

theorem request_eq : request OgReceiverLaterBad.ifc OgReceiverLaterBad.own OgReceiverLaterBad.ph OgReceiverLaterBad.main_rows
    OgReceiverLaterBad.start OgReceiverLaterBad.result OgReceiverLaterBad.after := rfl

theorem verdict_type : validate11 OgReceiverLaterBad.g OgReceiverLaterBad.ifc OgReceiverLaterBad.own OgReceiverLaterBad.ph
    OgReceiverLaterBad.evidence 0 OgReceiverLaterBad.start OgReceiverLaterBad.main_rows OgReceiverLaterBad.result OgReceiverLaterBad.after = false :=
  OgReceiverLaterBad.verdict

end Core0.OgReceiverLaterBad.Contracts
