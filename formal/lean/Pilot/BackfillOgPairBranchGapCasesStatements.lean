import Pilot.BackfillOgPairBranchGapCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgPairBranchGap.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairBranchGap.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned unitT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 21),
    ((OgSpec.descriptor [] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 27)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.perform (.watch 2 (1, []) []) 7),
    (.declare 3 8),
    (.eval (.atom (.copyInt (.Via 0 []))) (.test 9 12)),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 11)),
    (.fallTo 15),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (3, [])) 14)),
    (.fallTo 15),
    (.perform (.touch 2) 16),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 17)] ++
    [
    (.perform (.last 2) 18),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.ignore 19)),
    (.perform (.last 2) 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22),
    (.declare 0 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 24)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairBranchGap.evidence = [
    [
    row 1 [off, off, hole, off, off] [],
    row 2 [off, off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [off, off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [off, off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 6 [off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 7 [off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 8 [off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 9 [off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 12 [off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 10 [off, onBit, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 13 [off, onBit, hole, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 11 [off, onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 14 [off, onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 15 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 16 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 17 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 18 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 19 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 20 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 21 [off] [],
    row 22 [off] [((.lOpen .block), [])],
    row 23 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 26 [] []],
    [
    row 27 [off] []]] := by rfl

theorem request_eq : request OgPairBranchGap.ifc OgPairBranchGap.own OgPairBranchGap.ph OgPairBranchGap.main_rows
    OgPairBranchGap.start OgPairBranchGap.result OgPairBranchGap.after := rfl

theorem verdict_type : validate11 OgPairBranchGap.g OgPairBranchGap.ifc OgPairBranchGap.own OgPairBranchGap.ph
    OgPairBranchGap.evidence 0 OgPairBranchGap.start OgPairBranchGap.main_rows OgPairBranchGap.result OgPairBranchGap.after = true :=
  OgPairBranchGap.verdict

end Core0.OgPairBranchGap.Contracts

namespace Core0.OgPairBranchGapBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairBranchGapBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned unitT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 21),
    ((OgSpec.descriptor [] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 27)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.perform (.watch 2 (1, []) []) 7),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.ignore 8)),
    (.declare 3 9),
    (.eval (.atom (.copyInt (.Via 0 []))) (.test 10 13)),
    (.openRegion .block 11),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 12)),
    (.fallTo 16),
    (.openRegion .block 14),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (3, [])) 15)),
    (.fallTo 16),
    (.perform (.touch 2) 17)] ++
    [
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 18),
    (.perform (.last 2) 19),
    (.perform (.last 2) 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22),
    (.declare 0 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 24)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairBranchGapBad.evidence = [
    [
    row 1 [off, off, hole, off, off] [],
    row 2 [off, off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [off, off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [off, off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 6 [off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 7 [off, onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])],
    [
    row 21 [off] [],
    row 22 [off] [((.lOpen .block), [])],
    row 23 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 26 [] []],
    [
    row 27 [off] []]] := by rfl

theorem request_eq : request OgPairBranchGapBad.ifc OgPairBranchGapBad.own OgPairBranchGapBad.ph OgPairBranchGapBad.main_rows
    OgPairBranchGapBad.start OgPairBranchGapBad.result OgPairBranchGapBad.after := rfl

theorem verdict_type : validate11 OgPairBranchGapBad.g OgPairBranchGapBad.ifc OgPairBranchGapBad.own OgPairBranchGapBad.ph
    OgPairBranchGapBad.evidence 0 OgPairBranchGapBad.start OgPairBranchGapBad.main_rows OgPairBranchGapBad.result OgPairBranchGapBad.after = false :=
  OgPairBranchGapBad.verdict

end Core0.OgPairBranchGapBad.Contracts

namespace Core0.OgPairBreakValue.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairBreakValue.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 14),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 15)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 5)),
    (.declare 1 6),
    (.openRegion (.iter 6 6) 7),
    (.openRegion .block 8),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))] 9),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.lit (.unit ()))) .leave),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, some ((.Owner (2, [])), 11), none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairBreakValue.evidence = [
    [
    row 1 [off, off, hole] [],
    row 2 [off, off, hole] [((.lOpen .block), [])],
    row 3 [off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [onBit, off, hole] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [onBit, off, hole] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [onBit, off, hole] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [onBit, onBit, hole] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [onBit, onBit, (.unit true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [onBit, onBit, (.unit true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 13 [] []],
    [
    row 14 [off, onBit] []],
    [
    row 15 [off] []]] := by rfl

theorem request_eq : request OgPairBreakValue.ifc OgPairBreakValue.own OgPairBreakValue.ph OgPairBreakValue.main_rows
    OgPairBreakValue.start OgPairBreakValue.result OgPairBreakValue.after := rfl

theorem verdict_type : validate11 OgPairBreakValue.g OgPairBreakValue.ifc OgPairBreakValue.own OgPairBreakValue.ph
    OgPairBreakValue.evidence 0 OgPairBreakValue.start OgPairBreakValue.main_rows OgPairBreakValue.result OgPairBreakValue.after = true :=
  OgPairBreakValue.verdict

end Core0.OgPairBreakValue.Contracts

namespace Core0.OgPairBreakValueBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairBreakValueBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 16),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 17)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.openRegion (.iter 7 7) 8),
    (.openRegion .block 9),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))] 10),
    (.perform (.watch 1 (0, []) []) 11),
    (.eval (.atom (.lit (.unit ()))) .leave),
    (.perform (.touch 1) 13),
    (.perform (.last 1) 14),
    (.perform (.last 1) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, some ((.Owner (3, [])), 12), none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairBreakValueBad.evidence = [
    [
    row 1 [off, hole, off, hole] [],
    row 2 [off, hole, off, hole] [((.lOpen .block), [])],
    row 3 [off, hole, off, hole] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 8 [onBit, hole, onBit, hole] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 9 [onBit, hole, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 10 [onBit, hole, onBit, hole] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]] ++
    [
    row 11 [onBit, hole, onBit, hole] [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0 : Int))))]), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 16 [] []],
    [
    row 17 [off, onBit] []]] := by rfl

theorem request_eq : request OgPairBreakValueBad.ifc OgPairBreakValueBad.own OgPairBreakValueBad.ph OgPairBreakValueBad.main_rows
    OgPairBreakValueBad.start OgPairBreakValueBad.result OgPairBreakValueBad.after := rfl

theorem verdict_type : validate11 OgPairBreakValueBad.g OgPairBreakValueBad.ifc OgPairBreakValueBad.own OgPairBreakValueBad.ph
    OgPairBreakValueBad.evidence 0 OgPairBreakValueBad.start OgPairBreakValueBad.main_rows OgPairBreakValueBad.result OgPairBreakValueBad.after = false :=
  OgPairBreakValueBad.verdict

end Core0.OgPairBreakValueBad.Contracts

namespace Core0.OgPairCapture.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairCapture.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 12),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 14)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.openRegion .block 6),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 7)),
    (.fallTo 8),
    (.perform (.last 2) 9),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 10)),
    (.perform (.last 2) 11),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairCapture.evidence = [
    [
    row 1 [off, hole] [],
    row 2 [off, hole] [((.lOpen .block), [])],
    row 3 [off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 6 [onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 7 [onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 8 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 9 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 11 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 12 [] []],
    [
    row 13 [off] []],
    [
    row 14 [off] []]] := by rfl

theorem request_eq : request OgPairCapture.ifc OgPairCapture.own OgPairCapture.ph OgPairCapture.main_rows
    OgPairCapture.start OgPairCapture.result OgPairCapture.after := rfl

theorem verdict_type : validate11 OgPairCapture.g OgPairCapture.ifc OgPairCapture.own OgPairCapture.ph
    OgPairCapture.evidence 0 OgPairCapture.start OgPairCapture.main_rows OgPairCapture.result OgPairCapture.after = true :=
  OgPairCapture.verdict

end Core0.OgPairCapture.Contracts

namespace Core0.OgPairCaptureBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairCaptureBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 12),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 13),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 14)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 6)),
    (.openRegion .block 7),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 8)),
    (.fallTo 9),
    (.perform (.last 2) 10),
    (.perform (.last 2) 11),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairCaptureBad.evidence = [
    [
    row 1 [off, hole] [],
    row 2 [off, hole] [((.lOpen .block), [])],
    row 3 [off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 12 [] []],
    [
    row 13 [off] []],
    [
    row 14 [off] []]] := by rfl

theorem request_eq : request OgPairCaptureBad.ifc OgPairCaptureBad.own OgPairCaptureBad.ph OgPairCaptureBad.main_rows
    OgPairCaptureBad.start OgPairCaptureBad.result OgPairCaptureBad.after := rfl

theorem verdict_type : validate11 OgPairCaptureBad.g OgPairCaptureBad.ifc OgPairCaptureBad.own OgPairCaptureBad.ph
    OgPairCaptureBad.evidence 0 OgPairCaptureBad.start OgPairCaptureBad.main_rows OgPairCaptureBad.result OgPairCaptureBad.after = false :=
  OgPairCaptureBad.verdict

end Core0.OgPairCaptureBad.Contracts

namespace Core0.OgPairCaptureView.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairCaptureView.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 20),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 21)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watchMut 3 (0, []) []) 7),
    (.perform (.lastMut 3) 8),
    (.openRegion .block 9),
    (.openRegion .block 10),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 11)),
    (.fallTo 12),
    (.fallTo 13),
    (.perform (.watchMut 3 (0, []) []) 14),
    (.perform (.lastMut 3) 15),
    (.perform (.watch 2 (0, []) []) 16),
    (.perform (.touch 2) 17)] ++
    [
    (.perform (.last 2) 18),
    (.perform (.last 2) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairCaptureView.evidence = [
    [
    row 1 [off, hole, hole, off] [],
    row 2 [off, hole, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([], []), [(.mk 3 (0, []) [])]),
    row 8 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 9 [onBit, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 10 [onBit, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 11 [onBit, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 12 [onBit, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 13 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 14 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([], []), [(.mk 3 (0, []) [])]),
    row 15 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 16 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 17 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 18 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 19 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]],
    [
    row 20 [] []],
    [
    row 21 [off] []]] := by rfl

theorem request_eq : request OgPairCaptureView.ifc OgPairCaptureView.own OgPairCaptureView.ph OgPairCaptureView.main_rows
    OgPairCaptureView.start OgPairCaptureView.result OgPairCaptureView.after := rfl

theorem verdict_type : validate11 OgPairCaptureView.g OgPairCaptureView.ifc OgPairCaptureView.own OgPairCaptureView.ph
    OgPairCaptureView.evidence 0 OgPairCaptureView.start OgPairCaptureView.main_rows OgPairCaptureView.result OgPairCaptureView.after = true :=
  OgPairCaptureView.verdict

end Core0.OgPairCaptureView.Contracts

namespace Core0.OgPairCaptureViewBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairCaptureViewBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 20),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 21)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watchMut 3 (0, []) []) 7),
    (.perform (.watch 2 (0, []) []) 8),
    (.perform (.lastMut 3) 9),
    (.openRegion .block 10),
    (.openRegion .block 11),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.fallTo 13),
    (.fallTo 14),
    (.perform (.watchMut 3 (0, []) []) 15),
    (.perform (.lastMut 3) 16),
    (.perform (.touch 2) 17)] ++
    [
    (.perform (.last 2) 18),
    (.perform (.last 2) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairCaptureViewBad.evidence = [
    [
    row 1 [off, hole, hole, off] [],
    row 2 [off, hole, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 20 [] []],
    [
    row 21 [off] []]] := by rfl

theorem request_eq : request OgPairCaptureViewBad.ifc OgPairCaptureViewBad.own OgPairCaptureViewBad.ph OgPairCaptureViewBad.main_rows
    OgPairCaptureViewBad.start OgPairCaptureViewBad.result OgPairCaptureViewBad.after := rfl

theorem verdict_type : validate11 OgPairCaptureViewBad.g OgPairCaptureViewBad.ifc OgPairCaptureViewBad.own OgPairCaptureViewBad.ph
    OgPairCaptureViewBad.evidence 0 OgPairCaptureViewBad.start OgPairCaptureViewBad.main_rows OgPairCaptureViewBad.result OgPairCaptureViewBad.after = false :=
  OgPairCaptureViewBad.verdict

end Core0.OgPairCaptureViewBad.Contracts

namespace Core0.OgPairClosureGap.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairClosureGap.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 16)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.perform (.touch 1) 8),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.int (1 : Int)))) (.ignore 10)),
    (.fallTo 11),
    (.perform (.last 1) 12),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 13)),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairClosureGap.evidence = [
    [
    row 1 [off, hole, hole, off] [],
    row 2 [off, hole, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 8 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 10 [onBit, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 11 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 12 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 13 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 14 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]],
    [
    row 15 [] []],
    [
    row 16 [off] []]] := by rfl

theorem request_eq : request OgPairClosureGap.ifc OgPairClosureGap.own OgPairClosureGap.ph OgPairClosureGap.main_rows
    OgPairClosureGap.start OgPairClosureGap.result OgPairClosureGap.after := rfl

theorem verdict_type : validate11 OgPairClosureGap.g OgPairClosureGap.ifc OgPairClosureGap.own OgPairClosureGap.ph
    OgPairClosureGap.evidence 0 OgPairClosureGap.start OgPairClosureGap.main_rows OgPairClosureGap.result OgPairClosureGap.after = true :=
  OgPairClosureGap.verdict

end Core0.OgPairClosureGap.Contracts

namespace Core0.OgPairClosureGapBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairClosureGapBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 16)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 8)),
    (.perform (.touch 1) 9),
    (.openRegion .block 10),
    (.eval (.atom (.lit (.int (1 : Int)))) (.ignore 11)),
    (.fallTo 12),
    (.perform (.last 1) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairClosureGapBad.evidence = [
    [
    row 1 [off, hole, hole, off] [],
    row 2 [off, hole, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 15 [] []],
    [
    row 16 [off] []]] := by rfl

theorem request_eq : request OgPairClosureGapBad.ifc OgPairClosureGapBad.own OgPairClosureGapBad.ph OgPairClosureGapBad.main_rows
    OgPairClosureGapBad.start OgPairClosureGapBad.result OgPairClosureGapBad.after := rfl

theorem verdict_type : validate11 OgPairClosureGapBad.g OgPairClosureGapBad.ifc OgPairClosureGapBad.own OgPairClosureGapBad.ph
    OgPairClosureGapBad.evidence 0 OgPairClosureGapBad.start OgPairClosureGapBad.main_rows OgPairClosureGapBad.result OgPairClosureGapBad.after = false :=
  OgPairClosureGapBad.verdict

end Core0.OgPairClosureGapBad.Contracts
