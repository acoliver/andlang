import Pilot.BackfillOgPairReassignCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgPairReassign.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairReassign.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 14)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (2, []) []) 7),
    (.perform (.watch 1 (0, []) []) 8),
    (.perform (.touch 1) 9),
    (.perform (.last 1) 10),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 11)),
    (.perform (.last 1) 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairReassign.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (2, []))))], [(1, [])]), []),
    row 8 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 10 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]] ++
    [
    row 11 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 12 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]],
    [
    row 13 [] []],
    [
    row 14 [off] []]] := by rfl

theorem request_eq : request OgPairReassign.ifc OgPairReassign.own OgPairReassign.ph OgPairReassign.main_rows
    OgPairReassign.start OgPairReassign.result OgPairReassign.after := rfl

theorem verdict_type : validate11 OgPairReassign.g OgPairReassign.ifc OgPairReassign.own OgPairReassign.ph
    OgPairReassign.evidence 0 OgPairReassign.start OgPairReassign.main_rows OgPairReassign.result OgPairReassign.after = true :=
  OgPairReassign.verdict

end Core0.OgPairReassign.Contracts

namespace Core0.OgPairReceiver.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairReceiver.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 9),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 10),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 11)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 6)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 7)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 8),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairReceiver.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 6 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 9 [] []],
    [
    row 10 [off] []],
    [
    row 11 [off, off] []]] := by rfl

theorem request_eq : request OgPairReceiver.ifc OgPairReceiver.own OgPairReceiver.ph OgPairReceiver.main_rows
    OgPairReceiver.start OgPairReceiver.result OgPairReceiver.after := rfl

theorem verdict_type : validate11 OgPairReceiver.g OgPairReceiver.ifc OgPairReceiver.own OgPairReceiver.ph
    OgPairReceiver.evidence 0 OgPairReceiver.start OgPairReceiver.main_rows OgPairReceiver.result OgPairReceiver.after = true :=
  OgPairReceiver.verdict

end Core0.OgPairReceiver.Contracts

namespace Core0.OgPairReturned.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairReturned.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 4),
    ((OgSpec.descriptor [] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 14)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.defer [] 3),
    (.returnView 0 []),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.ignore 8)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairReturned.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off] [],
    row 5 [off] [((.lOpen .block), [])],
    row 6 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])],
    row 12 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 13 [] []],
    [
    row 14 [off, onBit] []]] := by rfl

theorem request_eq : request OgPairReturned.ifc OgPairReturned.own OgPairReturned.ph OgPairReturned.main_rows
    OgPairReturned.start OgPairReturned.result OgPairReturned.after := rfl

theorem verdict_type : validate11 OgPairReturned.g OgPairReturned.ifc OgPairReturned.own OgPairReturned.ph
    OgPairReturned.evidence 0 OgPairReturned.start OgPairReturned.main_rows OgPairReturned.result OgPairReturned.after = true :=
  OgPairReturned.verdict

end Core0.OgPairReturned.Contracts

namespace Core0.OgPairReturnedBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairReturnedBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 4),
    ((OgSpec.descriptor [] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 14)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.defer [(.inspect (.copyInt (.Via 0 []))), (.assign (.Via 0 []) (.lit (.int (0 : Int))))] 3),
    (.returnView 0 []),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.ignore 8)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairReturnedBad.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [(.inspect (.copyInt (.Via 0 []))), (.assign (.Via 0 []) (.lit (.int (0 : Int))))])]],
    [
    row 4 [off] [],
    row 5 [off] [((.lOpen .block), [])],
    row 6 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])],
    row 12 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 13 [] []],
    [
    row 14 [off, onBit] []]] := by rfl

theorem request_eq : request OgPairReturnedBad.ifc OgPairReturnedBad.own OgPairReturnedBad.ph OgPairReturnedBad.main_rows
    OgPairReturnedBad.start OgPairReturnedBad.result OgPairReturnedBad.after := rfl

theorem verdict_type : validate11 OgPairReturnedBad.g OgPairReturnedBad.ifc OgPairReturnedBad.own OgPairReturnedBad.ph
    OgPairReturnedBad.evidence 0 OgPairReturnedBad.start OgPairReturnedBad.main_rows OgPairReturnedBad.result OgPairReturnedBad.after = false :=
  OgPairReturnedBad.verdict

end Core0.OgPairReturnedBad.Contracts

namespace Core0.OgPairSaved.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairSaved.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 12),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 13),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 14)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 5)),
    (.declare 1 6),
    (.openRegion .block 7),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))] 8),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 9)),
    (.fallTo 10),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 11),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairSaved.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [onBit, off] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [onBit, onBit] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 12 [] []],
    [
    row 13 [off, onBit] []],
    [
    row 14 [off] []]] := by rfl

theorem request_eq : request OgPairSaved.ifc OgPairSaved.own OgPairSaved.ph OgPairSaved.main_rows
    OgPairSaved.start OgPairSaved.result OgPairSaved.after := rfl

theorem verdict_type : validate11 OgPairSaved.g OgPairSaved.ifc OgPairSaved.own OgPairSaved.ph
    OgPairSaved.evidence 0 OgPairSaved.start OgPairSaved.main_rows OgPairSaved.result OgPairSaved.after = true :=
  OgPairSaved.verdict

end Core0.OgPairSaved.Contracts

namespace Core0.OgPairSavedBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairSavedBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 16)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.openRegion .block 8),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))] 9),
    (.perform (.watch 1 (0, []) []) 10),
    (.fallTo 11),
    (.perform (.touch 1) 12),
    (.perform (.last 1) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairSavedBad.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 8 [onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 9 [onBit, hole, onBit] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 10 [onBit, hole, onBit] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 15 [] []],
    [
    row 16 [off, onBit] []]] := by rfl

theorem request_eq : request OgPairSavedBad.ifc OgPairSavedBad.own OgPairSavedBad.ph OgPairSavedBad.main_rows
    OgPairSavedBad.start OgPairSavedBad.result OgPairSavedBad.after := rfl

theorem verdict_type : validate11 OgPairSavedBad.g OgPairSavedBad.ifc OgPairSavedBad.own OgPairSavedBad.ph
    OgPairSavedBad.evidence 0 OgPairSavedBad.start OgPairSavedBad.main_rows OgPairSavedBad.result OgPairSavedBad.after = false :=
  OgPairSavedBad.verdict

end Core0.OgPairSavedBad.Contracts

namespace Core0.OgPairStored.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairStored.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 16),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 17)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (2, []) []) 7),
    (.perform (.watch 3 (0, []) []) 8),
    (.perform (.touch 2) 9),
    (.perform (.touch 3) 10),
    (.perform (.last 2) 11),
    (.perform (.last 3) 12),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 13)),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairStored.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, []))))], [(2, [])]), []),
    row 8 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []),
    row 9 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []),
    row 10 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(3, (.loan (.loc (0, []))))], [(3, [])]), []),
    row 12 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 13 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 14 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 15 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]],
    [
    row 16 [] []],
    [
    row 17 [off] []]] := by rfl

theorem request_eq : request OgPairStored.ifc OgPairStored.own OgPairStored.ph OgPairStored.main_rows
    OgPairStored.start OgPairStored.result OgPairStored.after := rfl

theorem verdict_type : validate11 OgPairStored.g OgPairStored.ifc OgPairStored.own OgPairStored.ph
    OgPairStored.evidence 0 OgPairStored.start OgPairStored.main_rows OgPairStored.result OgPairStored.after = true :=
  OgPairStored.verdict

end Core0.OgPairStored.Contracts

namespace Core0.OgPairStoredBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairStoredBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 16),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 17)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (2, []) []) 7),
    (.perform (.watch 3 (0, []) []) 8),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 9)),
    (.perform (.touch 2) 10),
    (.perform (.touch 3) 11),
    (.perform (.last 2) 12),
    (.perform (.last 3) 13),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairStoredBad.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, []))))], [(2, [])]), []),
    row 8 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])],
    [
    row 16 [] []],
    [
    row 17 [off] []]] := by rfl

theorem request_eq : request OgPairStoredBad.ifc OgPairStoredBad.own OgPairStoredBad.ph OgPairStoredBad.main_rows
    OgPairStoredBad.start OgPairStoredBad.result OgPairStoredBad.after := rfl

theorem verdict_type : validate11 OgPairStoredBad.g OgPairStoredBad.ifc OgPairStoredBad.own OgPairStoredBad.ph
    OgPairStoredBad.evidence 0 OgPairStoredBad.start OgPairStoredBad.main_rows OgPairStoredBad.result OgPairStoredBad.after = false :=
  OgPairStoredBad.verdict

end Core0.OgPairStoredBad.Contracts

namespace Core0.OgParamAlias.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgParamAlias.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT (.record intT (.record (.record intT intT) unitT))) (.record intT intT))), (.byBorrow, intT)] (.owned intT) [unitT, intT, unitT, intT, unitT, intT, intT, unitT, intT, intT, intT, intT]), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record (.record intT (.record intT (.record (.record intT intT) unitT))) (.record intT intT)), intT]), 34),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 49),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 50),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 51),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record (.record intT intT) unitT))))] (.owned intT) []), 52),
    ((OgSpec.descriptor [] (.owned intT) []), 53),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 54)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 11 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (11, [])) 8)),
    (.declare 12 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (12, [])) 10)),
    (.declare 3 11),
    (.eval (.call 0 [(.lend (.Owner (11, [])))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst]))]) (.test 13 21)),
    (.openRegion .block 14),
    (.declare 5 15),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Snd, .Snd, .Fst, .Snd]))) (.store (.Owner (5, [])) 16)),
    (.declare 7 17)] ++
    [
    (.eval (.call 0 [(.lend (.Via 0 [.Fst, .Snd, .Snd, .Fst, .Fst]))]) (.store (.Owner (7, [])) 18)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeExpr (.call 5 [(.lend (.Owner (7, []))), (.lend (.Owner (5, [])))]))]) (.store (.Owner (3, [])) 19)),
    (.perform (.inspect (.copyInt (.Via 0 [.Fst, .Snd, .Snd, .Fst, .Fst]))) 20),
    (.fallTo 29),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst]))]) (.test 22 27)),
    (.openRegion .block 23),
    (.declare 8 24),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Snd, .Fst]))) (.store (.Owner (8, [])) 25)),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (3, [])) 26)),
    (.fallTo 29),
    (.openRegion .block 28),
    (.fallTo 29),
    (.declare 10 30),
    (.eval (.call 0 [(.lend (.Owner (12, [])))]) (.store (.Owner (10, [])) 31)),
    (.declare 13 32),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (10, [])))]) (.store (.Owner (13, [])) 33)),
    (.eval (.atom (.move (13, []))) .give)] ++
    [
    (.openRegion .block 35),
    (.declare 0 36),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 37)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeExpr (.call 8 []))]) (.ignore 38)),
    (.declare 1 39),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ())))))) (.store (.Owner (1, [.Fst])) 40)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Fst, .Snd, .Snd, .Fst, .Fst])) 41)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (1, [.Fst, .Snd, .Snd, .Fst, .Snd])) 42)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Fst])) 43)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Snd, .Snd])) 44)),
    (.declare 2 45),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 46)),
    (.eval (.call 1 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 47)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgParamAlias.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, off, hole, off, hole, off, off, hole, off, off, off, off] [],
    row 6 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, off, hole, off, hole, off, off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 7 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, off, hole, off, hole, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 11)])],
    row 8 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, off, hole, off, hole, off, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 11)])],
    row 9 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, off, hole, off, hole, off, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 11)])],
    row 10 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, off, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 11)])],
    row 11 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, off, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 12 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 13 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 21 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]] ++
    [
    row 14 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 22 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 27 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 15 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 23 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 28 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 16 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, onBit, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 24 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 29 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 17 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, onBit, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]] ++
    [
    row 25 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, onBit, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 30 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 18 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, onBit, hole, onBit, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 26 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, onBit, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 31 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 19 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, onBit, hole, onBit, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 32 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 20 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, onBit, hole, onBit, off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])],
    row 33 [(.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off, hole, onBit, hole, off, hole, off, off, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]],
    [
    row 34 [off, (.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off] [],
    row 35 [off, (.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off] [((.lOpen .block), [])],
    row 36 [off, (.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 37 [onBit, (.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 38 [onBit, (.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 39 [onBit, (.record (.record off (.record off (.record (.record off off) hole))) (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 43 [off, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record onBit off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 44 [off, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 45 [off, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [off, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [off, (.record (.record onBit (.record onBit (.record (.record onBit onBit) (.unit true)))) (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 48 [off] []],
    [
    row 49 [onBit] []],
    [
    row 50 [off, off] []],
    [
    row 51 [off, onBit] []],
    [
    row 52 [(.record off (.record off (.record (.record off off) hole)))] []],
    [
    row 53 [] []],
    [
    row 54 [off, onBit] []]] := by rfl

theorem request_eq : request OgParamAlias.ifc OgParamAlias.own OgParamAlias.ph OgParamAlias.main_rows
    OgParamAlias.start OgParamAlias.result OgParamAlias.after := rfl

theorem verdict_type : validate11 OgParamAlias.g OgParamAlias.ifc OgParamAlias.own OgParamAlias.ph
    OgParamAlias.evidence 0 OgParamAlias.start OgParamAlias.main_rows OgParamAlias.result OgParamAlias.after = true :=
  OgParamAlias.verdict

end Core0.OgParamAlias.Contracts

namespace Core0.OgPrintHold.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPrintHold.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 8),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) []), 14),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT, intT, intT]), 26),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 63),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 65),
    ((OgSpec.descriptor [] (.owned intT) []), 66)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 []) 7)),
    (.eval (.atom (.copyInt (.Via 0 []))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.perform (.inspect (.copyInt (.Via 0 []))) 11),
    (.perform (.inspect (.copyInt (.Via 1 []))) 12),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 13)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 15),
    (.perform (.inspect (.copyInt (.Via 0 []))) 16),
    (.borrow .Shared (.Via 0 []) 17)] ++
    [
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.ignore 18)),
    (.perform (.inspect (.copyInt (.Via 2 []))) 19),
    (.borrow .Shared (.Via 2 []) 20),
    (.eval (.call 0 [(.lend (.Via 3 []))]) (.ignore 21)),
    (.endChild 22),
    (.fallTo 23),
    (.endChild 24),
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 27),
    (.declare 0 28),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 29)),
    (.declare 1 30),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 31)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 32),
    (.borrow .Shared (.Owner (0, [])) 33),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 34))] ++
    [
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.ignore 35)),
    (.endChild 36),
    (.fallTo 37),
    (.declare 2 38),
    (.declare 5 39),
    (.declare 3 40),
    (.declare 4 41),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 42),
    (.borrow .Shared (.Owner (0, [])) 43),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 44)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 45)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 46)),
    (.endChild 47),
    (.fallTo 48),
    (.eval (.atom (.move (5, []))) (.store (.Owner (2, [])) 49)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 50),
    (.declare 6 51)] ++
    [
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (6, [])) 52)),
    (.declare 7 53),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 54)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 55),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 56),
    (.declare 8 57),
    (.borrow .Shared (.Owner (0, [])) 58),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (8, [])) 59)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (8, [])))]) (.ignore 60)),
    (.endChild 61),
    (.fallTo 62),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPrintHold.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off] [],
    row 6 [off] [((.lOpen .block), [])],
    row 7 [off] [((.lOpen .block), [])]],
    [
    row 8 [off, off, off] [],
    row 9 [off, off, off] [((.lOpen .block), [])],
    row 10 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 11 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 12 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 13 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 14 [off, off] [],
    row 15 [off, off] [((.lOpen .block), [])],
    row 16 [off, off] [((.lOpen .block), [])],
    row 17 [off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])],
    row 18 [off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])],
    row 19 [off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])],
    row 20 [off, off] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])],
    row 21 [off, off] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])],
    row 22 [off, off] [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])],
    row 23 [off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]] ++
    [
    row 24 [off, off] [(.lHidden, []), ((.lOpen .block), [])],
    row 25 [off, off] [((.lOpen .block), [])]],
    [
    row 26 [off, off, off, off, off, off, off, off, off] [],
    row 27 [off, off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 28 [off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 36 [onBit, onBit, off, off, off, off, off, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 37 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, off, onBit, off, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, off, onBit, onBit, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 46 [onBit, onBit, off, onBit, onBit, onBit, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [onBit, onBit, off, onBit, onBit, onBit, off, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, off, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, onBit, onBit, onBit, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, onBit, onBit, onBit, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 56 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 63 [off] []],
    [
    row 64 [onBit] []],
    [
    row 65 [off, onBit] []],
    [
    row 66 [] []]] := by rfl

theorem request_eq : request OgPrintHold.ifc OgPrintHold.own OgPrintHold.ph OgPrintHold.main_rows
    OgPrintHold.start OgPrintHold.result OgPrintHold.after := rfl

theorem verdict_type : validate11 OgPrintHold.g OgPrintHold.ifc OgPrintHold.own OgPrintHold.ph
    OgPrintHold.evidence 0 OgPrintHold.start OgPrintHold.main_rows OgPrintHold.result OgPrintHold.after = true :=
  OgPrintHold.verdict

end Core0.OgPrintHold.Contracts
