import Pilot.BackfillOgFrozenSlotsCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgFrozenSlots.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFrozenSlots.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) intT))] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) intT))] (.owned intT) [unitT, intT, intT, intT, (.record intT intT), (.record intT intT), intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) intT), (.record intT intT)]), 22),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 35),
    ((OgSpec.descriptor [] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 37)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 5 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 6)),
    (.declare 6 7),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.declare 2 12),
    (.eval (.atom (.copyInt (.Owner (5, [.Fst])))) (.store (.Owner (2, [])) 13)),
    (.declare 3 14),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 15)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (6, [.Fst])))]) (.store (.Owner (2, [])) 16)),
    (.declare 4 17)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 18)),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (4, [])) 19)),
    (.declare 7 20),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (7, [])) 21)),
    (.eval (.atom (.move (7, []))) .give),
    (.openRegion .block 23),
    (.declare 0 24),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 25)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst, .Snd])) 26)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd])) 27)),
    (.declare 1 28),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Fst])) 30)),
    (.eval (.call 5 []) (.store (.Owner (1, [.Snd])) 31)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Snd]))), (.takeMove (1, []))]) (.ignore 32)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 33)),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFrozenSlots.evidence = [
    [
    row 1 [(.record (.record off off) off)] [],
    row 2 [(.record (.record off off) off)] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) off), hole, off, off, off, (.record off off), (.record off off), off] [],
    row 4 [(.record (.record off off) off), hole, off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) off), hole, off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5)])],
    row 6 [(.record (.record off off) off), hole, off, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 5)])],
    row 7 [(.record (.record off off) off), hole, off, off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 8 [(.record (.record off off) off), hole, off, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 9 [(.record (.record off off) off), hole, off, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 10 [(.record (.record off off) off), hole, off, off, off, (.record onBit onBit), (.record onBit onBit), off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 11 [(.record (.record off off) off), hole, off, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 12 [(.record (.record off off) off), hole, off, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]] ++
    [
    row 13 [(.record (.record off off) off), hole, onBit, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 14 [(.record (.record off off) off), hole, onBit, off, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 15 [(.record (.record off off) off), hole, onBit, onBit, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 16 [(.record (.record off off) off), hole, onBit, onBit, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 17 [(.record (.record off off) off), hole, onBit, onBit, off, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 18 [(.record (.record off off) off), hole, onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 19 [(.record (.record off off) off), hole, onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 20 [(.record (.record off off) off), hole, onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])],
    row 21 [(.record (.record off off) off), hole, onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]],
    [
    row 22 [(.record (.record off off) off), (.record off off)] [],
    row 23 [(.record (.record off off) off), (.record off off)] [((.lOpen .block), [])],
    row 24 [(.record (.record off off) off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [(.record (.record onBit off) off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 26 [(.record (.record onBit onBit) off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 27 [(.record (.record onBit onBit) onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [(.record (.record onBit onBit) onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 29 [(.record (.record onBit onBit) onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 30 [(.record (.record onBit onBit) onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [(.record (.record onBit onBit) onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 32 [(.record (.record onBit onBit) onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record (.record onBit onBit) onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 34 [off, off] []],
    [
    row 35 [off, onBit] []],
    [
    row 36 [] []],
    [
    row 37 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgFrozenSlots.ifc OgFrozenSlots.own OgFrozenSlots.ph OgFrozenSlots.main_rows
    OgFrozenSlots.start OgFrozenSlots.result OgFrozenSlots.after := rfl

theorem verdict_type : validate11 OgFrozenSlots.g OgFrozenSlots.ifc OgFrozenSlots.own OgFrozenSlots.ph
    OgFrozenSlots.evidence 0 OgFrozenSlots.start OgFrozenSlots.main_rows OgFrozenSlots.result OgFrozenSlots.after = true :=
  OgFrozenSlots.verdict

end Core0.OgFrozenSlots.Contracts

namespace Core0.OgFrozenView.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFrozenView.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) intT)))] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 3),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) intT))), (.byBorrow, intT)] (.owned intT) [unitT, unitT, intT, intT, (.record intT intT), (.record intT intT), intT, intT]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record (.record intT intT) intT)), (.record intT intT), (.record intT intT), intT]), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 40),
    ((OgSpec.descriptor [] (.owned intT) []), 41),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 42)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Snd, .Fst]),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 6 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 10)),
    (.declare 7 11),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (7, [])) 12)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.bindView 13)),
    (.endChild 14),
    (.fallTo 15),
    (.declare 4 16),
    (.eval (.call 1 [(.lend (.Owner (6, [])))]) (.store (.Owner (4, [])) 17))] ++
    [
    (.declare 5 18),
    (.declare 8 19),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Owner (6, [.Fst])))]) (.store (.Owner (8, [])) 20)),
    (.eval (.call 4 [(.lend (.Owner (8, []))), (.lend (.Owner (7, [.Snd])))]) (.store (.Owner (5, [])) 21)),
    (.declare 9 22),
    (.eval (.call 4 [(.lend (.Owner (5, []))), (.lend (.Via 1 []))]) (.store (.Owner (9, [])) 23)),
    (.eval (.atom (.move (9, []))) .give),
    (.openRegion .block 25),
    (.declare 0 26),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 27)),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Snd, .Fst, .Fst])) 28)),
    (.eval (.atom (.lit (.int (6 : Int)))) (.store (.Owner (0, [.Snd, .Fst, .Snd])) 29)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd, .Snd])) 30)),
    (.declare 1 31),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (1, [])) 32)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst]))), (.takeMove (1, []))]) (.ignore 33)),
    (.declare 2 34)] ++
    [
    (.eval (.atom (.lit (.record (.int (3 : Int)) (.int (4 : Int))))) (.store (.Owner (2, [])) 35)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst]))), (.takeMove (2, []))]) (.ignore 36)),
    (.declare 3 37),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 38)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 39)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFrozenView.evidence = [
    [
    row 1 [(.record off (.record (.record off off) off))] [],
    row 2 [(.record off (.record (.record off off) off))] [((.lOpen .block), [])]],
    [
    row 3 [(.record off off), off] [],
    row 4 [(.record off off), off] [((.lOpen .block), [])],
    row 5 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 7 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record off off), (.record off off), off, off] [],
    row 8 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record off off), (.record off off), off, off] [((.lOpen .block), [])],
    row 9 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 10 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record onBit onBit), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 11 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record onBit onBit), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])],
    row 12 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record onBit onBit), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])],
    row 13 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record onBit onBit), (.record onBit onBit), off, off] [((.lChild .Shared (.param 0 [.Snd, .Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])],
    row 14 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record onBit onBit), (.record onBit onBit), off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])],
    row 15 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record onBit onBit), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])],
    row 16 [(.record off (.record (.record off off) off)), off, hole, hole, off, off, (.record onBit onBit), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]] ++
    [
    row 17 [(.record off (.record (.record off off) off)), off, hole, hole, onBit, off, (.record onBit onBit), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])],
    row 18 [(.record off (.record (.record off off) off)), off, hole, hole, onBit, off, (.record onBit onBit), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])],
    row 19 [(.record off (.record (.record off off) off)), off, hole, hole, onBit, off, (.record onBit onBit), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])],
    row 20 [(.record off (.record (.record off off) off)), off, hole, hole, onBit, off, (.record onBit onBit), (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])],
    row 21 [(.record off (.record (.record off off) off)), off, hole, hole, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])],
    row 22 [(.record off (.record (.record off off) off)), off, hole, hole, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])],
    row 23 [(.record off (.record (.record off off) off)), off, hole, hole, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]],
    [
    row 24 [(.record off (.record (.record off off) off)), (.record off off), (.record off off), off] [],
    row 25 [(.record off (.record (.record off off) off)), (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 26 [(.record off (.record (.record off off) off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 27 [(.record onBit (.record (.record off off) off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [(.record onBit (.record (.record onBit off) off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [(.record onBit (.record (.record onBit onBit) off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 31 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [(.record onBit (.record (.record onBit onBit) onBit)), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 34 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [(.record onBit (.record (.record onBit onBit) onBit)), (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 40 [off, off] []],
    [
    row 41 [] []],
    [
    row 42 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgFrozenView.ifc OgFrozenView.own OgFrozenView.ph OgFrozenView.main_rows
    OgFrozenView.start OgFrozenView.result OgFrozenView.after := rfl

theorem verdict_type : validate11 OgFrozenView.g OgFrozenView.ifc OgFrozenView.own OgFrozenView.ph
    OgFrozenView.evidence 0 OgFrozenView.start OgFrozenView.main_rows OgFrozenView.result OgFrozenView.after = true :=
  OgFrozenView.verdict

end Core0.OgFrozenView.Contracts

namespace Core0.OgGuard.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgGuard.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT (.record (.record intT intT) unitT))))), (.byBorrow, intT)] (.owned intT) [intT, intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 49),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT (.record intT (.record (.record intT intT) unitT)))), (.record intT (.record intT (.record intT (.record (.record intT intT) unitT)))), (.record intT (.record intT (.record intT (.record (.record intT intT) unitT)))), intT, intT, intT, intT]), 67),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 88),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT (.record (.record intT intT) unitT)))))] (.owned intT) []), 89),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 90),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 91),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 92),
    ((OgSpec.descriptor [] (.owned intT) []), 93)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 6 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 13)),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (2, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.store (.Owner (6, [])) 10)),
    (.fallTo 11),
    (.fallTo 48),
    (.fallTo 13),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 14 19)),
    (.openRegion .block 15),
    (.declare 3 16),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (3, [])) 17))] ++
    [
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (6, [])) 18)),
    (.fallTo 48),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 20 27)),
    (.openRegion .block 21),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Fst]))])), (.takeLiteral (.int (2 : Int)))]) (.test 22 26)),
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (10 : Int)))) (.store (.Owner (6, [])) 24)),
    (.fallTo 25),
    (.fallTo 48),
    (.fallTo 27),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 28 38)),
    (.openRegion .block 29),
    (.declare 5 30),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (5, [])) 31)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (5, [])) 32)),
    (.eval (.call 7 [(.lend (.Owner (5, []))), (.takeLiteral (.int (0 : Int)))]) (.test 33 37)),
    (.openRegion .block 34)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 35)),
    (.fallTo 36),
    (.fallTo 48),
    (.fallTo 38),
    (.openRegion .block 39),
    (.eval (.call 7 [(.lend (.Via 1 [])), (.takeLiteral (.int (0 : Int)))]) (.test 40 44)),
    (.openRegion .block 41),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (6, [])) 42)),
    (.fallTo 43),
    (.fallTo 48),
    (.fallTo 45),
    (.openRegion .block 46),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [])) 47)),
    (.fallTo 48),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 50),
    (.declare 1 51)] ++
    [
    (.perform (.inspect (.copyInt (.Via 0 []))) 52),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 55)),
    (.fallTo 66),
    (.openRegion .block 57),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 58 62)),
    (.openRegion .block 59),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (1, [])) 60)),
    (.fallTo 61),
    (.fallTo 66),
    (.fallTo 63),
    (.openRegion .block 64),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 65)),
    (.fallTo 66),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 68)] ++
    [
    (.declare 0 69),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (7 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))))) (.store (.Owner (0, [])) 70)),
    (.declare 1 71),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))))) (.store (.Owner (1, [])) 72)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 73)),
    (.declare 2 74),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (2 : Int))) (.unit ()))))))) (.store (.Owner (2, [])) 75)),
    (.declare 3 76),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 77)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 78)),
    (.declare 4 79),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (4, [])) 80)),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 81)),
    (.declare 5 82),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (5, [])) 83)),
    (.eval (.call 0 [(.lend (.Owner (2, []))), (.lend (.Owner (5, [])))]) (.ignore 84)),
    (.declare 6 85)] ++
    [
    (.eval (.atom (.lit (.int (-4 : Int)))) (.store (.Owner (6, [])) 86)),
    (.eval (.call 1 [(.lend (.Owner (6, [])))]) (.ignore 87)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgGuard.evidence = [
    [
    row 1 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [],
    row 2 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 4 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 13 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 5 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 14 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 19 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 6 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 15 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]] ++
    [
    row 20 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 27 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 7 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, onBit, off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 16 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 21 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 28 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 38 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 8 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, onBit, off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 12 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, onBit, off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 17 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, onBit, hole, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6)])]] ++
    [
    row 22 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 26 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 29 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 39 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 9 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, onBit, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 18 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 23 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 30 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 40 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 44 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]] ++
    [
    row 10 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, onBit, off, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 48 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 6)])],
    row 24 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 31 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 41 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 45 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 11 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, onBit, off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 25 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 32 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 42 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]] ++
    [
    row 46 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 33 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 37 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 43 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 47 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 34 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 35 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 36 [(.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]],
    [
    row 49 [off, off] [],
    row 50 [off, off] [((.lOpen .block), [])],
    row 51 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 52 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 53 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 56 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 54 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 57 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 55 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 58 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 62 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 66 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 59 [off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 63 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 60 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 64 [off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 61 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 65 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 67 [(.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [],
    row 68 [(.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [((.lOpen .block), [])],
    row 69 [(.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 70 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 71 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record off (.record off (.record off (.record (.record off off) hole)))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 72 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 73 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 74 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record off (.record off (.record off (.record (.record off off) hole)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 76 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 77 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 78 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 79 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 80 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 81 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 82 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 83 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 84 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 85 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 86 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 87 [(.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true))))), onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 88 [off, off] []],
    [
    row 89 [(.record off (.record off (.record off (.record (.record off off) hole))))] []],
    [
    row 90 [off] []],
    [
    row 91 [onBit, onBit] []],
    [
    row 92 [off, onBit] []],
    [
    row 93 [] []]] := by rfl

theorem request_eq : request OgGuard.ifc OgGuard.own OgGuard.ph OgGuard.main_rows
    OgGuard.start OgGuard.result OgGuard.after := rfl

theorem verdict_type : validate11 OgGuard.g OgGuard.ifc OgGuard.own OgGuard.ph
    OgGuard.evidence 0 OgGuard.start OgGuard.main_rows OgGuard.result OgGuard.after = true :=
  OgGuard.verdict

end Core0.OgGuard.Contracts

namespace Core0.OgGuardBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgGuardBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT unitT)))] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [(.record intT (.record intT unitT)), intT, unitT, (.record intT (.record intT unitT)), intT]), 4),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 38),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 43),
    ((OgSpec.descriptor [] (.owned intT) []), 44),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 45),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 48)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (1, [])) 7)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 8 17)),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.call 4 []) (.store (.Owner (2, [])) 11)),
    (.eval (.call 5 [(.lend (.Owner (2, [])))]) (.ignore 12)),
    (.declare 4 13),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (4, [])) 14)),
    (.eval (.atom (.move (2, []))) (.store (.Owner (4, [.Snd, .Fst])) 15)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 16)),
    (.fallTo 17)] ++
    [
    (.declare 5 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 33)),
    (.openRegion .block 20),
    (.perform (.watch 4 (1, [.Snd, .Fst]) []) 21),
    (.perform (.watch 5 (1, []) []) 22),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.test 23 30)),
    (.perform (.last 5) 24),
    (.openRegion .block 25),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (5, [])) 26)),
    (.perform (.last 4) 27),
    (.fallTo 28),
    (.perform (.last 4) 29),
    (.fallTo 36),
    (.perform (.last 5) 31),
    (.perform (.last 4) 32),
    (.fallTo 33),
    (.openRegion .block 34)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 35)),
    (.fallTo 36),
    (.perform (.last 4) 37),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 39),
    (.declare 0 40),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 41)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 42)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgGuardBad.evidence = [
    [
    row 1 [(.record off (.record off hole))] [],
    row 2 [(.record off (.record off hole))] [((.lOpen .block), [])],
    row 3 [(.record off (.record off hole))] [((.lOpen .block), [])]],
    [
    row 4 [off, (.record off (.record off hole)), off, hole, (.record off (.record off hole)), off] [],
    row 5 [off, (.record off (.record off hole)), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [])],
    row 6 [off, (.record off (.record off hole)), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 17 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 10 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 19 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]] ++
    [
    row 33 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 11 [off, (.record onBit (.record onBit (.unit true))), onBit, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 20 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 34 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 12 [off, (.record onBit (.record onBit (.unit true))), onBit, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 21 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), []),
    row 35 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 13 [off, (.record onBit (.record onBit (.unit true))), onBit, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 22 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(4, (.loan (.loc (1, [.Snd, .Fst])))), (5, (.loan (.loc (1, []))))], [(5, []), (4, [])]), []),
    row 36 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]] ++
    [
    row 14 [off, (.record onBit (.record onBit (.unit true))), onBit, hole, (.record onBit (.record onBit (.unit true))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 37 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 15 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record onBit (.record onBit (.unit true))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 16 [off, (.record onBit (.record onBit (.unit true))), off, hole, (.record off (.record off hole)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 38 [off] [],
    row 39 [off] [((.lOpen .block), [])],
    row 40 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 41 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 42 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 43 [off, onBit] []],
    [
    row 44 [] []],
    [
    row 45 [off] []],
    [
    row 46 [off] []],
    [
    row 47 [onBit] []],
    [
    row 48 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgGuardBad.ifc OgGuardBad.own OgGuardBad.ph OgGuardBad.main_rows
    OgGuardBad.start OgGuardBad.result OgGuardBad.after := rfl

theorem verdict_type : validate11 OgGuardBad.g OgGuardBad.ifc OgGuardBad.own OgGuardBad.ph
    OgGuardBad.evidence 0 OgGuardBad.start OgGuardBad.main_rows OgGuardBad.result OgGuardBad.after = false :=
  OgGuardBad.verdict

end Core0.OgGuardBad.Contracts

namespace Core0.OgGuardIndexBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgGuardIndexBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) [intT, intT, intT]), 4),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 29),
    ((OgSpec.descriptor [] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 37)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 []) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 9)),
    (.declare 3 10),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 11),
    (.openRegion .block 12),
    (.perform (.watch 3 (1, []) []) 13),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.test 14 19)),
    (.perform (.last 3) 15),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 17))] ++
    [
    (.fallTo 18),
    (.fallTo 28),
    (.perform (.last 3) 20),
    (.fallTo 21),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.test 22 25)),
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 24)),
    (.fallTo 28),
    (.openRegion .block 26),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (3, [])) 27)),
    (.fallTo 28),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 32)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 33)),
    (.eval (.call 1 [(.takeMove (0, []))]) (.ignore 34))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgGuardIndexBad.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [onBit, off, off, off] [],
    row 5 [onBit, off, off, off] [((.lOpen .block), [])],
    row 6 [onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 9 [off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 10 [off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 11 [off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 12 [off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 13 [off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])],
    [
    row 29 [off] [],
    row 30 [off] [((.lOpen .block), [])],
    row 31 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 33 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 34 [off] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 35 [] []],
    [
    row 36 [off, onBit] []],
    [
    row 37 [off, onBit] []]] := by rfl

theorem request_eq : request OgGuardIndexBad.ifc OgGuardIndexBad.own OgGuardIndexBad.ph OgGuardIndexBad.main_rows
    OgGuardIndexBad.start OgGuardIndexBad.result OgGuardIndexBad.after := rfl

theorem verdict_type : validate11 OgGuardIndexBad.g OgGuardIndexBad.ifc OgGuardIndexBad.own OgGuardIndexBad.ph
    OgGuardIndexBad.evidence 0 OgGuardIndexBad.start OgGuardIndexBad.main_rows OgGuardIndexBad.result OgGuardIndexBad.after = false :=
  OgGuardIndexBad.verdict

end Core0.OgGuardIndexBad.Contracts

namespace Core0.OgGuardLiveBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgGuardLiveBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT unitT))) [intT, (.record intT (.record intT unitT)), (.record intT (.record intT unitT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [(.record intT (.record intT unitT)), unitT, intT, intT, intT, (.record intT (.record intT unitT))]), 14),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 52),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 57),
    ((OgSpec.descriptor [] (.owned intT) []), 58),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 59),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 60),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 61),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 62)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 3 11)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 10)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 12),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (3, [])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.declare 1 16),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 17))] ++
    [
    (.declare 5 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 47)),
    (.openRegion .block 20),
    (.perform (.watch 5 (1, [.Snd, .Fst]) []) 21),
    (.declare 4 22),
    (.declare 6 23),
    (.openRegion .block 24),
    (.declare 3 25),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (3, [])) 26)),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (1, [])) 27)),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (6, [])) 28)),
    (.fallTo 29),
    (.eval (.call 8 [(.lend (.Owner (6, [])))]) (.test 30 40)),
    (.openRegion .block 31),
    (.perform (.watch 6 (6, []) []) 32),
    (.eval (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]) (.test 33 38)),
    (.perform (.last 6) 34)] ++
    [
    (.openRegion .block 35),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [])) 36)),
    (.fallTo 37),
    (.fallTo 43),
    (.perform (.last 6) 39),
    (.fallTo 40),
    (.openRegion .block 41),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 42)),
    (.fallTo 43),
    (.perform (.last 5) 44),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (5, [])) 45)),
    (.perform (.last 5) 46),
    (.fallTo 50),
    (.openRegion .block 48),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 49)),
    (.fallTo 50),
    (.perform (.last 5) 51)] ++
    [
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 53),
    (.declare 0 54),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 55)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 56)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgGuardLiveBad.evidence = [
    [
    row 1 [off, off, (.record off (.record off hole)), (.record off (.record off hole))] [],
    row 2 [off, off, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [])],
    row 3 [off, off, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [])],
    row 11 [off, off, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [])],
    row 4 [off, off, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 12 [off, off, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 13 [off, off, (.record off (.record off hole)), (.record onBit (.record onBit (.unit true)))] [((.lOpen .block), [(.retireLocal 3)])],
    row 6 [off, onBit, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 7 [off, onBit, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]] ++
    [
    row 8 [off, onBit, (.record off (.record off hole)), (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])],
    row 9 [off, onBit, (.record onBit (.record onBit (.unit true))), (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])],
    row 10 [off, off, (.record onBit (.record onBit (.unit true))), (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 14 [off, (.record off (.record off hole)), hole, off, off, off, (.record off (.record off hole))] [],
    row 15 [off, (.record off (.record off hole)), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [])],
    row 16 [off, (.record off (.record off hole)), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 1)])],
    row 17 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 19 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 47 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 20 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 48 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 21 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), [])] ++
    [
    row 49 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, onBit, (.record off (.record off hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 22 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), []),
    row 50 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, onBit, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 23 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), []),
    row 51 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, onBit, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])],
    row 24 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), []),
    row 25 [off, (.record onBit (.record onBit (.unit true))), hole, off, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), []),
    row 26 [off, (.record onBit (.record onBit (.unit true))), hole, onBit, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])] (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), [])],
    [
    row 52 [off] [],
    row 53 [off] [((.lOpen .block), [])],
    row 54 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 55 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 57 [off, onBit] []],
    [
    row 58 [] []],
    [
    row 59 [off] []],
    [
    row 60 [off] []],
    [
    row 61 [onBit] []],
    [
    row 62 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgGuardLiveBad.ifc OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.main_rows
    OgGuardLiveBad.start OgGuardLiveBad.result OgGuardLiveBad.after := rfl

theorem verdict_type : validate11 OgGuardLiveBad.g OgGuardLiveBad.ifc OgGuardLiveBad.own OgGuardLiveBad.ph
    OgGuardLiveBad.evidence 0 OgGuardLiveBad.start OgGuardLiveBad.main_rows OgGuardLiveBad.result OgGuardLiveBad.after = false :=
  OgGuardLiveBad.verdict

end Core0.OgGuardLiveBad.Contracts

namespace Core0.OgGuardMoveBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgGuardMoveBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, (.record intT (.record intT (.record intT unitT))))] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record intT (.record intT unitT))))] (.owned intT) [(.record intT (.record intT (.record intT unitT))), intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT (.record intT unitT)))]), 29),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT unitT))))] (.owned intT) []), 34)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 6)),
    (.declare 2 7),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 8 11)),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 10)),
    (.fallTo 28),
    (.openRegion .block 12),
    (.perform (.watch 2 (1, []) []) 13),
    (.eval (.call 0 [(.takeMove (1, []))]) (.test 14 19)),
    (.perform (.last 2) 15),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 17))] ++
    [
    (.fallTo 18),
    (.fallTo 28),
    (.perform (.last 2) 20),
    (.fallTo 21),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 22 25)),
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [])) 24)),
    (.fallTo 28),
    (.openRegion .block 26),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [])) 27)),
    (.fallTo 28),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (1 : Int)) (.unit ())))))) (.store (.Owner (0, [])) 32)),
    (.eval (.call 1 [(.takeMove (0, []))]) (.ignore 33)),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgGuardMoveBad.evidence = [
    [
    row 1 [(.record onBit (.record onBit (.record onBit (.unit true))))] [],
    row 2 [(.record onBit (.record onBit (.record onBit (.unit true))))] [((.lOpen .block), [])]],
    [
    row 3 [(.record onBit (.record onBit (.record onBit (.unit true)))), (.record off (.record off (.record off hole))), off] [],
    row 4 [(.record onBit (.record onBit (.record onBit (.unit true)))), (.record off (.record off (.record off hole))), off] [((.lOpen .block), [])],
    row 5 [(.record onBit (.record onBit (.record onBit (.unit true)))), (.record off (.record off (.record off hole))), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 8 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 11 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 9 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 12 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 10 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 13 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 28 [(.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true)))), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 29 [(.record off (.record off (.record off hole)))] [],
    row 30 [(.record off (.record off (.record off hole)))] [((.lOpen .block), [])],
    row 31 [(.record off (.record off (.record off hole)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [(.record onBit (.record onBit (.record onBit (.unit true))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 33 [(.record off (.record off (.record off hole)))] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 34 [(.record off (.record off (.record off hole)))] []]] := by rfl

theorem request_eq : request OgGuardMoveBad.ifc OgGuardMoveBad.own OgGuardMoveBad.ph OgGuardMoveBad.main_rows
    OgGuardMoveBad.start OgGuardMoveBad.result OgGuardMoveBad.after := rfl

theorem verdict_type : validate11 OgGuardMoveBad.g OgGuardMoveBad.ifc OgGuardMoveBad.own OgGuardMoveBad.ph
    OgGuardMoveBad.evidence 0 OgGuardMoveBad.start OgGuardMoveBad.main_rows OgGuardMoveBad.result OgGuardMoveBad.after = false :=
  OgGuardMoveBad.verdict

end Core0.OgGuardMoveBad.Contracts

namespace Core0.OgGuardSelfBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgGuardSelfBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [(.record intT intT), intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 19),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 31),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 33)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [.Fst])) 4)),
    (.eval (.call 3 []) (.store (.Owner (2, [.Snd])) 5)),
    (.declare 3 6),
    (.perform (.inspect (.copyInt (.Via 1 []))) 7),
    (.eval (.call 4 [(.lend (.Via 1 [])), (.takeLiteral (.int (1 : Int)))]) (.test 8 15)),
    (.openRegion .block 9),
    (.eval (.call 2 [(.takeMove (2, []))]) (.test 10 14)),
    (.openRegion .block 11),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 12)),
    (.fallTo 13),
    (.fallTo 18),
    (.fallTo 15),
    (.openRegion .block 16),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (2, [.Snd])))]))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.fallTo 18),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 22)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (7 : Int)))]) (.ignore 23)),
    (.declare 1 24),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 25)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 28),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgGuardSelfBad.evidence = [
    [
    row 1 [off, off, (.record off off), off] [],
    row 2 [off, off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, off, (.record onBit off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 6 [off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 7 [off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 8 [off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 15 [off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 9 [off, off, (.record onBit onBit), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 16 [off, off, (.record onBit onBit), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 10 [off, off, (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 14 [off, off, (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 17 [off, off, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 11 [off, off, (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 15 [off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 18 [off, off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 12 [off, off, (.record off off), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 16 [off, off, (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 13 [off, off, (.record off off), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 18 [off, off, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 19 [off, off] [],
    row 20 [off, off] [((.lOpen .block), [])],
    row 21 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 27 [(.record onBit onBit)] [],
    row 28 [(.record onBit onBit)] [((.lOpen .block), [])]],
    [
    row 29 [] []],
    [
    row 30 [off, onBit] []],
    [
    row 31 [off] []],
    [
    row 32 [onBit] []],
    [
    row 33 [off, onBit] []]] := by rfl

theorem request_eq : request OgGuardSelfBad.ifc OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.main_rows
    OgGuardSelfBad.start OgGuardSelfBad.result OgGuardSelfBad.after := rfl

theorem verdict_type : validate11 OgGuardSelfBad.g OgGuardSelfBad.ifc OgGuardSelfBad.own OgGuardSelfBad.ph
    OgGuardSelfBad.evidence 0 OgGuardSelfBad.start OgGuardSelfBad.main_rows OgGuardSelfBad.result OgGuardSelfBad.after = false :=
  OgGuardSelfBad.verdict

end Core0.OgGuardSelfBad.Contracts
