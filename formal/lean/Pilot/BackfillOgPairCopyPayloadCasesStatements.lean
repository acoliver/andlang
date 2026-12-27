import Pilot.BackfillOgPairCopyPayloadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgPairCopyPayload.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairCopyPayload.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT intT)), intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 12)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (5 : Int)))))) (.store (.Owner (0, [])) 4)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.test 5 11)),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd])))) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (0, [])) 9)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 10),
    (.fallTo 11),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairCopyPayload.evidence = [
    [
    row 1 [(.record off (.record hole off)), off] [],
    row 2 [(.record off (.record hole off)), off] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 10 [(.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 12 [(.record off (.record hole off))] []]] := by rfl

theorem request_eq : request OgPairCopyPayload.ifc OgPairCopyPayload.own OgPairCopyPayload.ph OgPairCopyPayload.main_rows
    OgPairCopyPayload.start OgPairCopyPayload.result OgPairCopyPayload.after := rfl

theorem verdict_type : validate11 OgPairCopyPayload.g OgPairCopyPayload.ifc OgPairCopyPayload.own OgPairCopyPayload.ph
    OgPairCopyPayload.evidence 0 OgPairCopyPayload.start OgPairCopyPayload.main_rows OgPairCopyPayload.result OgPairCopyPayload.after = true :=
  OgPairCopyPayload.verdict

end Core0.OgPairCopyPayload.Contracts

namespace Core0.OgPairDeferOrder.Emitted.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairDeferOrder.Emitted.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 10)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))] 8),
    (.defer [(.touch 1), (.last 1)] 9),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairDeferOrder.Emitted.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 8 [onBit, hole, onBit] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int)))), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit] [((.lOpen .block), [(.touch 1), (.last 1), (.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int)))), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 10 [] []]] := by rfl

theorem request_eq : request OgPairDeferOrder.Emitted.ifc OgPairDeferOrder.Emitted.own OgPairDeferOrder.Emitted.ph OgPairDeferOrder.Emitted.main_rows
    OgPairDeferOrder.Emitted.start OgPairDeferOrder.Emitted.result OgPairDeferOrder.Emitted.after := rfl

theorem verdict_type : validate11 OgPairDeferOrder.Emitted.g OgPairDeferOrder.Emitted.ifc OgPairDeferOrder.Emitted.own OgPairDeferOrder.Emitted.ph
    OgPairDeferOrder.Emitted.evidence 0 OgPairDeferOrder.Emitted.start OgPairDeferOrder.Emitted.main_rows OgPairDeferOrder.Emitted.result OgPairDeferOrder.Emitted.after = true :=
  OgPairDeferOrder.Emitted.verdict

end Core0.OgPairDeferOrder.Emitted.Contracts

namespace Core0.OgPairDeferOrderBad.Emitted.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairDeferOrderBad.Emitted.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 10)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.defer [(.touch 1), (.last 1)] 8),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))] 9),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairDeferOrderBad.Emitted.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 8 [onBit, hole, onBit] [((.lOpen .block), [(.touch 1), (.last 1), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int)))), (.touch 1), (.last 1), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 10 [] []]] := by rfl

theorem request_eq : request OgPairDeferOrderBad.Emitted.ifc OgPairDeferOrderBad.Emitted.own OgPairDeferOrderBad.Emitted.ph OgPairDeferOrderBad.Emitted.main_rows
    OgPairDeferOrderBad.Emitted.start OgPairDeferOrderBad.Emitted.result OgPairDeferOrderBad.Emitted.after := rfl

theorem verdict_type : validate11 OgPairDeferOrderBad.Emitted.g OgPairDeferOrderBad.Emitted.ifc OgPairDeferOrderBad.Emitted.own OgPairDeferOrderBad.Emitted.ph
    OgPairDeferOrderBad.Emitted.evidence 0 OgPairDeferOrderBad.Emitted.start OgPairDeferOrderBad.Emitted.main_rows OgPairDeferOrderBad.Emitted.result OgPairDeferOrderBad.Emitted.after = false :=
  OgPairDeferOrderBad.Emitted.verdict

end Core0.OgPairDeferOrderBad.Emitted.Contracts

namespace Core0.OgPairFields.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairFields.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 14)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd])) 7)),
    (.perform (.watch 1 (0, [.Fst]) []) 8),
    (.eval (.call 2 [(.lend (.Owner (0, [.Snd])))]) (.ignore 9)),
    (.perform (.touch 1) 10),
    (.perform (.last 1) 11),
    (.perform (.last 1) 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairFields.evidence = [
    [
    row 1 [(.record off off), hole, off] [],
    row 2 [(.record off off), hole, off] [((.lOpen .block), [])],
    row 3 [(.record off off), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [(.record off off), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [(.record onBit off), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [(.record onBit onBit), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 8 [(.record onBit onBit), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []),
    row 9 [(.record onBit onBit), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []),
    row 10 [(.record onBit onBit), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), [])] ++
    [
    row 11 [(.record onBit onBit), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 12 [(.record onBit onBit), hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]],
    [
    row 13 [] []],
    [
    row 14 [off] []]] := by rfl

theorem request_eq : request OgPairFields.ifc OgPairFields.own OgPairFields.ph OgPairFields.main_rows
    OgPairFields.start OgPairFields.result OgPairFields.after := rfl

theorem verdict_type : validate11 OgPairFields.g OgPairFields.ifc OgPairFields.own OgPairFields.ph
    OgPairFields.evidence 0 OgPairFields.start OgPairFields.main_rows OgPairFields.result OgPairFields.after = true :=
  OgPairFields.verdict

end Core0.OgPairFields.Contracts

namespace Core0.OgPairIndex.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairIndex.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 16)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 5)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 6)),
    (.perform (.watch 2 (0, []) []) 7),
    (.perform (.touch 2) 8),
    (.perform (.last 2) 9),
    (.declare 2 10),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 11)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 12),
    (.eval (.atom (.move (2, []))) (.store (.Owner (0, [])) 13)),
    (.perform (.last 2) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairIndex.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 8 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 9 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]] ++
    [
    row 11 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 12 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 13 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 14 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]],
    [
    row 15 [] []],
    [
    row 16 [off, onBit] []]] := by rfl

theorem request_eq : request OgPairIndex.ifc OgPairIndex.own OgPairIndex.ph OgPairIndex.main_rows
    OgPairIndex.start OgPairIndex.result OgPairIndex.after := rfl

theorem verdict_type : validate11 OgPairIndex.g OgPairIndex.ifc OgPairIndex.own OgPairIndex.ph
    OgPairIndex.evidence 0 OgPairIndex.start OgPairIndex.main_rows OgPairIndex.result OgPairIndex.after = true :=
  OgPairIndex.verdict

end Core0.OgPairIndex.Contracts

namespace Core0.OgPairIndexBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairIndexBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 16)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 5)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 6)),
    (.perform (.watch 2 (0, []) []) 7),
    (.declare 2 8),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 9)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 10),
    (.eval (.atom (.move (2, []))) (.store (.Owner (0, [])) 11)),
    (.perform (.touch 2) 12),
    (.perform (.last 2) 13),
    (.perform (.last 2) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairIndexBad.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 8 [onBit, hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 9 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 10 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 15 [] []],
    [
    row 16 [off, onBit] []]] := by rfl

theorem request_eq : request OgPairIndexBad.ifc OgPairIndexBad.own OgPairIndexBad.ph OgPairIndexBad.main_rows
    OgPairIndexBad.start OgPairIndexBad.result OgPairIndexBad.after := rfl

theorem verdict_type : validate11 OgPairIndexBad.g OgPairIndexBad.ifc OgPairIndexBad.own OgPairIndexBad.ph
    OgPairIndexBad.evidence 0 OgPairIndexBad.start OgPairIndexBad.main_rows OgPairIndexBad.result OgPairIndexBad.after = false :=
  OgPairIndexBad.verdict

end Core0.OgPairIndexBad.Contracts

namespace Core0.OgPairJoin.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairJoin.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 21),
    ((OgSpec.descriptor [] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 31)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.perform (.watch 2 (3, []) []) 7),
    (.perform (.inspect (.copyInt (.Via 0 []))) 8),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.perform (.watch 2 (1, []) []) 11),
    (.fallTo 15),
    (.openRegion .block 13),
    (.perform (.watch 2 (3, []) []) 14),
    (.fallTo 15),
    (.perform (.watch 2 (3, []) []) 16),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.ignore 17))] ++
    [
    (.perform (.touch 2) 18),
    (.perform (.last 2) 19),
    (.perform (.last 2) 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22),
    (.declare 0 23),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 24)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 25)),
    (.declare 1 26),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 27)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 28)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairJoin.evidence = [
    [
    row 1 [off, off, hole, off] [],
    row 2 [off, off, hole, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 8 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 9 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 12 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])] ++
    [
    row 10 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 13 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 11 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 14 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 15 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 15 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 16 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 17 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 18 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 19 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 20 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 21 [off, off] [],
    row 22 [off, off] [((.lOpen .block), [])],
    row 23 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 26 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 27 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 28 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 29 [] []],
    [
    row 30 [off, onBit] []],
    [
    row 31 [off] []]] := by rfl

theorem request_eq : request OgPairJoin.ifc OgPairJoin.own OgPairJoin.ph OgPairJoin.main_rows
    OgPairJoin.start OgPairJoin.result OgPairJoin.after := rfl

theorem verdict_type : validate11 OgPairJoin.g OgPairJoin.ifc OgPairJoin.own OgPairJoin.ph
    OgPairJoin.evidence 0 OgPairJoin.start OgPairJoin.main_rows OgPairJoin.result OgPairJoin.after = true :=
  OgPairJoin.verdict

end Core0.OgPairJoin.Contracts

namespace Core0.OgPairJoinBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairJoinBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 20),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 30)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.perform (.watch 2 (3, []) []) 7),
    (.perform (.inspect (.copyInt (.Via 0 []))) 8),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.perform (.watch 2 (1, []) []) 11),
    (.fallTo 15),
    (.openRegion .block 13),
    (.perform (.watch 2 (3, []) []) 14),
    (.fallTo 15),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.ignore 16)),
    (.perform (.touch 2) 17)] ++
    [
    (.perform (.last 2) 18),
    (.perform (.last 2) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 21),
    (.declare 0 22),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 23)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 24)),
    (.declare 1 25),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 26)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 27)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairJoinBad.evidence = [
    [
    row 1 [off, off, hole, off] [],
    row 2 [off, off, hole, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 8 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 9 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 12 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])] ++
    [
    row 10 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 13 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 11 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 14 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 15 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 15 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 16 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 17 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 18 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 19 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 20 [off, off] [],
    row 21 [off, off] [((.lOpen .block), [])],
    row 22 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 27 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 28 [] []],
    [
    row 29 [off, onBit] []],
    [
    row 30 [off] []]] := by rfl

theorem request_eq : request OgPairJoinBad.ifc OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.main_rows
    OgPairJoinBad.start OgPairJoinBad.result OgPairJoinBad.after := rfl

theorem verdict_type : validate11 OgPairJoinBad.g OgPairJoinBad.ifc OgPairJoinBad.own OgPairJoinBad.ph
    OgPairJoinBad.evidence 0 OgPairJoinBad.start OgPairJoinBad.main_rows OgPairJoinBad.result OgPairJoinBad.after = false :=
  OgPairJoinBad.verdict

end Core0.OgPairJoinBad.Contracts

namespace Core0.OgPairMatchArm.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairMatchArm.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT (.record intT intT))), unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) []), 26)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)),
    (.openRegion .block 8),
    (.perform (.watch 2 (0, [.Snd, .Snd]) [.Fst]) 9),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Snd]) 10),
    (.perform (.touch 2) 11),
    (.perform (.touch 3) 12),
    (.perform (.last 2) 13),
    (.perform (.last 3) 14),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (0, [])) 15)),
    (.perform (.last 2) 16),
    (.perform (.last 3) 17)] ++
    [
    (.fallTo 20),
    (.openRegion .block 19),
    (.fallTo 20),
    (.perform (.last 2) 21),
    (.perform (.last 3) 22),
    (.perform (.last 2) 23),
    (.perform (.last 3) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairMatchArm.evidence = [
    [
    row 1 [(.record off (.record hole (.record off off))), hole] [],
    row 2 [(.record off (.record hole (.record off off))), hole] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 9 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), []),
    row 20 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []),
    row 21 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []),
    row 22 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []),
    row 23 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd])]), []),
    row 24 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 14 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 25 [] []],
    [
    row 26 [(.record off (.record hole (.record off off)))] []]] := by rfl

theorem request_eq : request OgPairMatchArm.ifc OgPairMatchArm.own OgPairMatchArm.ph OgPairMatchArm.main_rows
    OgPairMatchArm.start OgPairMatchArm.result OgPairMatchArm.after := rfl

theorem verdict_type : validate11 OgPairMatchArm.g OgPairMatchArm.ifc OgPairMatchArm.own OgPairMatchArm.ph
    OgPairMatchArm.evidence 0 OgPairMatchArm.start OgPairMatchArm.main_rows OgPairMatchArm.result OgPairMatchArm.after = true :=
  OgPairMatchArm.verdict

end Core0.OgPairMatchArm.Contracts

namespace Core0.OgPairPattern.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairPattern.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT (.record intT intT))), unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) []), 24)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)),
    (.openRegion .block 8),
    (.perform (.watch 2 (0, [.Snd, .Snd]) [.Fst]) 9),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Snd]) 10),
    (.perform (.touch 2) 11),
    (.perform (.touch 3) 12),
    (.perform (.last 2) 13),
    (.perform (.last 3) 14),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (0, [])) 15)),
    (.perform (.last 2) 16),
    (.perform (.last 3) 17)] ++
    [
    (.fallTo 18),
    (.perform (.last 2) 19),
    (.perform (.last 3) 20),
    (.perform (.last 2) 21),
    (.perform (.last 3) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairPattern.evidence = [
    [
    row 1 [(.record off (.record hole (.record off off))), hole] [],
    row 2 [(.record off (.record hole (.record off off))), hole] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 9 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), []),
    row 20 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []),
    row 21 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []),
    row 22 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), []),
    row 13 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd])]), []),
    row 14 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 16 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 23 [] []],
    [
    row 24 [(.record off (.record hole (.record off off)))] []]] := by rfl

theorem request_eq : request OgPairPattern.ifc OgPairPattern.own OgPairPattern.ph OgPairPattern.main_rows
    OgPairPattern.start OgPairPattern.result OgPairPattern.after := rfl

theorem verdict_type : validate11 OgPairPattern.g OgPairPattern.ifc OgPairPattern.own OgPairPattern.ph
    OgPairPattern.evidence 0 OgPairPattern.start OgPairPattern.main_rows OgPairPattern.result OgPairPattern.after = true :=
  OgPairPattern.verdict

end Core0.OgPairPattern.Contracts
