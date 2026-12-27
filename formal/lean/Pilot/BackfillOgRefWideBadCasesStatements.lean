import Pilot.BackfillOgRefWideBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRefWideBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefWideBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) intT))] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) intT))] (.owned intT) [unitT, (.record intT intT)]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) intT)]), 13)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 6)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.bindView 7)),
    (.endChild 8),
    (.fallTo 9),
    (.borrow .Shared (.Via 0 []) 10),
    (.openRegion .block 11),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Via 1 [.Snd]) 12)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.atom (.lit (.record (.record (.int (5 : Int)) (.int (6 : Int))) (.int (0 : Int))))) (.store (.Owner (0, [])) 16)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 17))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefWideBad.evidence = [
    [
    row 1 [(.record (.record off off) off)] [],
    row 2 [(.record (.record off off) off)] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) off), hole, (.record off off)] [],
    row 4 [(.record (.record off off) off), hole, (.record off off)] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) off), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 6 [(.record (.record off off) off), hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])],
    row 7 [(.record (.record off off) off), hole, (.record onBit onBit)] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 8 [(.record (.record off off) off), hole, (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 2)])],
    row 9 [(.record (.record off off) off), hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record (.record off off) off), hole, (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 11 [(.record (.record off off) off), hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 13 [(.record (.record off off) off)] [],
    row 14 [(.record (.record off off) off)] [((.lOpen .block), [])],
    row 15 [(.record (.record off off) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])]]] := by rfl

theorem request_eq : request OgRefWideBad.ifc OgRefWideBad.own OgRefWideBad.ph OgRefWideBad.main_rows
    OgRefWideBad.start OgRefWideBad.result OgRefWideBad.after := rfl

theorem verdict_type : validate11 OgRefWideBad.g OgRefWideBad.ifc OgRefWideBad.own OgRefWideBad.ph
    OgRefWideBad.evidence 0 OgRefWideBad.start OgRefWideBad.main_rows OgRefWideBad.result OgRefWideBad.after = false :=
  OgRefWideBad.verdict

end Core0.OgRefWideBad.Contracts

namespace Core0.OgReturnAfter.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgReturnAfter.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 4),
    ((OgSpec.descriptor [] (.owned intT) [intT, unitT, intT, intT, intT, intT]), 8),
    ((OgSpec.descriptor [] (.owned unitT) []), 24),
    ((OgSpec.descriptor [] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 30)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 []) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 11)),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 2 15),
    (.perform (.touch 1) 16),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 17))] ++
    [
    (.perform (.last 1) 18),
    (.declare 4 19),
    (.declare 5 20),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 21)),
    (.eval (.call 7 [(.lend (.Owner (5, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 22)),
    (.perform (.last 1) 23),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 25),
    (.eval (.call 2 []) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgReturnAfter.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off, off] [],
    row 5 [off, off] [((.lOpen .block), [])],
    row 6 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 8 [off, hole, off, off, off, off] [],
    row 9 [off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 10 [off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 11 [off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 13 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 14 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 18 [onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 19 [onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 20 [onBit, hole, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 21 [onBit, hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 22 [onBit, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 23 [onBit, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 24 [] [],
    row 25 [] [((.lOpen .block), [])],
    row 26 [] [((.lOpen .block), [])]],
    [
    row 27 [] []],
    [
    row 28 [off] []],
    [
    row 29 [onBit] []],
    [
    row 30 [off, off] []]] := by rfl

theorem request_eq : request OgReturnAfter.ifc OgReturnAfter.own OgReturnAfter.ph OgReturnAfter.main_rows
    OgReturnAfter.start OgReturnAfter.result OgReturnAfter.after := rfl

theorem verdict_type : validate11 OgReturnAfter.g OgReturnAfter.ifc OgReturnAfter.own OgReturnAfter.ph
    OgReturnAfter.evidence 0 OgReturnAfter.start OgReturnAfter.main_rows OgReturnAfter.result OgReturnAfter.after = true :=
  OgReturnAfter.verdict

end Core0.OgReturnAfter.Contracts

namespace Core0.OgReturnLive.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgReturnLive.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 4),
    ((OgSpec.descriptor [] (.owned intT) [intT, unitT, intT, intT]), 8),
    ((OgSpec.descriptor [] (.owned unitT) []), 19),
    ((OgSpec.descriptor [] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 25)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 []) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 11)),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 3 15),
    (.perform (.touch 1) 16),
    (.eval (.call 7 [(.takeExpr (.call 0 [(.lend (.Owner (0, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.perform (.last 1) 18),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 20),
    (.eval (.call 2 []) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgReturnLive.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off, off] [],
    row 5 [off, off] [((.lOpen .block), [])],
    row 6 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 8 [off, hole, off, off] [],
    row 9 [off, hole, off, off] [((.lOpen .block), [])],
    row 10 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 11 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 12 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 13 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 14 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 19 [] [],
    row 20 [] [((.lOpen .block), [])],
    row 21 [] [((.lOpen .block), [])]],
    [
    row 22 [] []],
    [
    row 23 [off] []],
    [
    row 24 [onBit] []],
    [
    row 25 [onBit, onBit] []]] := by rfl

theorem request_eq : request OgReturnLive.ifc OgReturnLive.own OgReturnLive.ph OgReturnLive.main_rows
    OgReturnLive.start OgReturnLive.result OgReturnLive.after := rfl

theorem verdict_type : validate11 OgReturnLive.g OgReturnLive.ifc OgReturnLive.own OgReturnLive.ph
    OgReturnLive.evidence 0 OgReturnLive.start OgReturnLive.main_rows OgReturnLive.result OgReturnLive.after = false :=
  OgReturnLive.verdict

end Core0.OgReturnLive.Contracts

namespace Core0.OgReturnNames.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgReturnNames.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT, intT]), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 23),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 31)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 8)),
    (.declare 1 9),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 10)),
    (.perform (.watch 2 (1, []) []) 11),
    (.declare 4 12),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 13 16)),
    (.openRegion .block 14),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (4, [])) 15)),
    (.fallTo 21),
    (.openRegion .block 17)] ++
    [
    (.perform (.touch 2) 18),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 19)),
    (.perform (.last 2) 20),
    (.fallTo 21),
    (.perform (.last 2) 22),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 24),
    (.declare 0 25),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 26)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 27)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgReturnNames.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, off, hole, off, off] [],
    row 6 [off, off, hole, off, off] [((.lOpen .block), [])],
    row 7 [off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 9 [off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 10 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 12 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 13 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 16 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 14 [off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 17 [off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 15 [off, onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 18 [off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 21 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 19 [off, onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 22 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])],
    row 20 [off, onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])],
    row 21 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]],
    [
    row 23 [off] [],
    row 24 [off] [((.lOpen .block), [])],
    row 25 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 26 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 27 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 28 [off] []],
    [
    row 29 [onBit] []],
    [
    row 30 [] []],
    [
    row 31 [off, onBit] []]] := by rfl

theorem request_eq : request OgReturnNames.ifc OgReturnNames.own OgReturnNames.ph OgReturnNames.main_rows
    OgReturnNames.start OgReturnNames.result OgReturnNames.after := rfl

theorem verdict_type : validate11 OgReturnNames.g OgReturnNames.ifc OgReturnNames.own OgReturnNames.ph
    OgReturnNames.evidence 0 OgReturnNames.start OgReturnNames.main_rows OgReturnNames.result OgReturnNames.after = true :=
  OgReturnNames.verdict

end Core0.OgReturnNames.Contracts

namespace Core0.OgSettledTest.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgSettledTest.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, (.record intT intT))] (.owned intT) [intT, intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT]), 11),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, (.record intT intT), intT]), 17),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT]), 36),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT, intT, intT, intT]), 42),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT]), 64),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT]), 81),
    ((OgSpec.descriptor [] (.owned intT) []), 93),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 94),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 95),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 96),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 97),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 98),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 99)]
    ([
    (.eval (.call 7 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.move (0, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 10 [(.takeExpr (.call 9 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 8)),
    (.declare 3 9),
    (.eval (.call 12 [(.takeExpr (.call 11 [(.lend (.Owner (2, []))), (.lend (.Via 1 [.Fst]))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 10)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 12),
    (.declare 2 13),
    (.eval (.call 10 [(.takeExpr (.call 9 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 14)),
    (.declare 3 15),
    (.eval (.call 11 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.move (3, []))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 2 19),
    (.declare 4 20),
    (.declare 3 21),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 22)),
    (.borrow .Shared (.Via 0 []) 23),
    (.eval (.atom (.copyInt (.Via 2 []))) (.store (.Owner (3, [.Fst])) 24)),
    (.eval (.call 0 []) (.store (.Owner (3, [.Snd])) 25)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 26)),
    (.endChild 27),
    (.fallTo 28),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 29 32)),
    (.openRegion .block 30),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 34))] ++
    [
    (.fallTo 35),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 37),
    (.declare 2 38),
    (.eval (.call 10 [(.takeExpr (.call 9 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 39)),
    (.declare 3 40),
    (.eval (.call 12 [(.takeExpr (.call 11 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))])), (.takeLiteral (.int (5 : Int)))]) (.store (.Owner (3, [])) 41)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 43),
    (.declare 1 44),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 45)),
    (.openRegion (.iter 45 45) 46),
    (.declare 3 47),
    (.declare 2 48),
    (.borrow .Shared (.Via 0 []) 49),
    (.eval (.call 13 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 50)),
    (.eval (.call 4 [(.lend (.Via 1 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 51))] ++
    [
    (.endChild 52),
    (.fallTo 53),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 54 58)),
    (.openRegion .block 55),
    (.eval (.call 13 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 56)),
    (.fallTo 57),
    .continueLoop,
    (.fallTo 59),
    (.declare 4 60),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 61)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 62)),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeMove (4, []))]) (.ignore 63)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 65),
    (.declare 2 66),
    (.declare 4 67),
    (.declare 3 68)] ++
    [
    (.borrow .Shared (.Via 0 []) 69),
    (.eval (.call 13 [(.lend (.Via 2 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 70)),
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 71)),
    (.endChild 72),
    (.fallTo 73),
    (.eval (.call 13 [(.lend (.Owner (4, []))), (.takeLiteral (.int (0 : Int)))]) (.test 74 77)),
    (.openRegion .block 75),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 76)),
    (.fallTo 80),
    (.openRegion .block 78),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [])) 79)),
    (.fallTo 80),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 82),
    (.declare 0 83),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 84)),
    (.eval (.call 14 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 85))] ++
    [
    (.declare 1 86),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [])) 87)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 88)),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 89)),
    (.declare 2 90),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 91)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 92)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgSettledTest.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 5 [off, (.record off off), off, off] [],
    row 6 [off, (.record off off), off, off] [((.lOpen .block), [])],
    row 7 [off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 10 [off, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 11 [off, off, off, off] [],
    row 12 [off, off, off, off] [((.lOpen .block), [])],
    row 13 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 14 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 15 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 16 [off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 17 [off, off, off, (.record off off), off] [],
    row 18 [off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 19 [off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 20 [off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)])],
    row 21 [off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 22 [off, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 23 [off, off, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 24 [off, off, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 25 [off, off, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 26 [off, off, off, (.record onBit onBit), onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]] ++
    [
    row 27 [off, off, off, (.record onBit onBit), onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 28 [off, off, off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 29 [off, off, off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 32 [off, off, off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 30 [off, off, off, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 33 [off, off, off, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 31 [off, off, onBit, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 34 [off, off, onBit, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 35 [off, off, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]],
    [
    row 36 [off, off, off, off] [],
    row 37 [off, off, off, off] [((.lOpen .block), [])],
    row 38 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 39 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 40 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 41 [off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 42 [off, off, off, off, off] [],
    row 43 [off, off, off, off, off] [((.lOpen .block), [])],
    row 44 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 45 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 46 [off, onBit, off, off, off] [((.lOpen (.iter 45 45)), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 47 [off, onBit, off, off, off] [((.lOpen (.iter 45 45)), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 48 [off, onBit, off, off, off] [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 49 [off, onBit, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 50 [off, onBit, onBit, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 51 [off, onBit, onBit, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 52 [off, onBit, onBit, onBit, off] [(.lHidden, []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 53 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 54 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 58 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 55 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 59 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 56 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 60 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 57 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 45 45)), [(.retireLocal 2), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 61 [off, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]] ++
    [
    row 62 [off, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 63 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]],
    [
    row 64 [off, off, off, off, off] [],
    row 65 [off, off, off, off, off] [((.lOpen .block), [])],
    row 66 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 67 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)])],
    row 68 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 69 [off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 70 [off, off, off, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 71 [off, off, off, onBit, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 72 [off, off, off, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 73 [off, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]] ++
    [
    row 74 [off, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 77 [off, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 75 [off, off, off, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 78 [off, off, off, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 76 [off, off, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 79 [off, off, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])],
    row 80 [off, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2)])]],
    [
    row 81 [off, off, off] [],
    row 82 [off, off, off] [((.lOpen .block), [])],
    row 83 [off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 84 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 85 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 86 [onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 87 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 88 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 89 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 90 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 91 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 92 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 93 [] []],
    [
    row 94 [off] []],
    [
    row 95 [onBit] []],
    [
    row 96 [off, off] []],
    [
    row 97 [onBit, onBit] []],
    [
    row 98 [off, onBit] []],
    [
    row 99 [off, onBit] []]] := by rfl

theorem request_eq : request OgSettledTest.ifc OgSettledTest.own OgSettledTest.ph OgSettledTest.main_rows
    OgSettledTest.start OgSettledTest.result OgSettledTest.after := rfl

theorem verdict_type : validate11 OgSettledTest.g OgSettledTest.ifc OgSettledTest.own OgSettledTest.ph
    OgSettledTest.evidence 0 OgSettledTest.start OgSettledTest.main_rows OgSettledTest.result OgSettledTest.after = true :=
  OgSettledTest.verdict

end Core0.OgSettledTest.Contracts

namespace Core0.OgSettledTestBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgSettledTestBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT]), 6),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT]), 12),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 26),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [] (.owned intT) []), 31)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 2 8),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (2, [])) 9)),
    (.declare 3 10),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 11)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 13),
    (.declare 0 14),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 15)),
    (.declare 2 16),
    (.declare 1 17)] ++
    [
    (.borrow .Shared (.Owner (0, [])) 18),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 19)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 20)),
    (.endChild 21),
    (.fallTo 22),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 23 25)),
    (.openRegion .block 24),
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgSettledTestBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, off, off, off] [],
    row 7 [off, off, off, off] [((.lOpen .block), [])],
    row 8 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 11 [off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 12 [off, off, off] [],
    row 13 [off, off, off] [((.lOpen .block), [])],
    row 14 [off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 17 [onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 18 [onBit, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]],
    [
    row 26 [off, onBit] []],
    [
    row 27 [off] []],
    [
    row 28 [onBit] []],
    [
    row 29 [off, off] []],
    [
    row 30 [onBit, onBit] []],
    [
    row 31 [] []]] := by rfl

theorem request_eq : request OgSettledTestBad.ifc OgSettledTestBad.own OgSettledTestBad.ph OgSettledTestBad.main_rows
    OgSettledTestBad.start OgSettledTestBad.result OgSettledTestBad.after := rfl

theorem verdict_type : validate11 OgSettledTestBad.g OgSettledTestBad.ifc OgSettledTestBad.own OgSettledTestBad.ph
    OgSettledTestBad.evidence 0 OgSettledTestBad.start OgSettledTestBad.main_rows OgSettledTestBad.result OgSettledTestBad.after = false :=
  OgSettledTestBad.verdict

end Core0.OgSettledTestBad.Contracts

namespace Core0.OgSliceBounds.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgSliceBounds.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT]), 14),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 25),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT]), 29),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT, intT, intT, intT]), 37),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 67),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 68),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 69),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 70),
    ((OgSpec.descriptor [] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 72)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 10)),
    (.fallTo 11),
    .continueLoop,
    (.fallTo 13),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 15),
    (.eval (.call 7 [(.takeExpr (.call 5 [(.lend (.Via 0 []))])), (.takeExpr (.call 5 [(.lend (.Via 1 []))]))]) (.test 16 18)),
    (.openRegion .block 17)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.declare 2 19),
    (.declare 3 20),
    (.eval (.call 5 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 21)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 22)),
    (.declare 4 23),
    (.eval (.call 8 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Via 1 []))]))]) (.store (.Owner (4, [])) 24)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 26),
    (.declare 1 27),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 28)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 30),
    (.declare 2 31),
    (.declare 3 32),
    (.declare 4 33),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (3, [])) 34))] ++
    [
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 35)),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 36)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 38),
    (.declare 0 39),
    (.eval (.call 9 []) (.store (.Owner (0, [])) 40)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 41)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2 : Int)))]) (.ignore 42)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3 : Int)))]) (.ignore 43)),
    (.declare 1 44),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 45)),
    (.declare 2 46),
    (.eval (.call 9 []) (.store (.Owner (2, [])) 47)),
    (.declare 3 48),
    (.eval (.call 9 []) (.store (.Owner (3, [])) 49)),
    (.eval (.call 10 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 50)),
    (.declare 4 51)] ++
    [
    (.declare 6 52),
    (.declare 7 53),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (6, [])) 54)),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.store (.Owner (7, [])) 55)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 56)),
    (.declare 5 57),
    (.declare 8 58),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (8, [])) 59)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.store (.Owner (5, [])) 60)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 61),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 62),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 63)),
    (.declare 9 64),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (9, [])) 65)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (9, [])))]) (.ignore 66)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgSliceBounds.evidence = [
    [
    row 1 [off, off, hole, off] [],
    row 2 [off, off, hole, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 13 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 10 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 14 [off, off, off, off, off] [],
    row 15 [off, off, off, off, off] [((.lOpen .block), [])],
    row 16 [off, off, off, off, off] [((.lOpen .block), [])],
    row 18 [off, off, off, off, off] [((.lOpen .block), [])],
    row 17 [off, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 19 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 20 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 21 [off, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 22 [off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 23 [off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 24 [off, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 25 [off, off] [],
    row 26 [off, off] [((.lOpen .block), [])],
    row 27 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 28 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 29 [off, off, off, off, off] [],
    row 30 [off, off, off, off, off] [((.lOpen .block), [])],
    row 31 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 32 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 33 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 34 [off, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 35 [off, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 36 [off, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 37 [off, off, off, off, off, off, off, off, off, off] [],
    row 38 [off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 39 [off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 40 [onBit, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 41 [onBit, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 42 [onBit, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [onBit, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 44 [onBit, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 47 [onBit, onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, onBit, onBit, onBit, off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, onBit, onBit, off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 57 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 67 [off] []],
    [
    row 68 [off, off] []],
    [
    row 69 [onBit, onBit] []],
    [
    row 70 [off, onBit] []],
    [
    row 71 [] []],
    [
    row 72 [off, onBit] []]] := by rfl

theorem request_eq : request OgSliceBounds.ifc OgSliceBounds.own OgSliceBounds.ph OgSliceBounds.main_rows
    OgSliceBounds.start OgSliceBounds.result OgSliceBounds.after := rfl

theorem verdict_type : validate11 OgSliceBounds.g OgSliceBounds.ifc OgSliceBounds.own OgSliceBounds.ph
    OgSliceBounds.evidence 0 OgSliceBounds.start OgSliceBounds.main_rows OgSliceBounds.result OgSliceBounds.after = true :=
  OgSliceBounds.verdict

end Core0.OgSliceBounds.Contracts

namespace Core0.OgSliceBoundsBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgSliceBoundsBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, unitT, intT, intT, intT, intT]), 14),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 49),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 50)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 10)),
    (.fallTo 11),
    .continueLoop,
    (.fallTo 13),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 15),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17))] ++
    [
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 18)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2 : Int)))]) (.ignore 19)),
    (.declare 1 20),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 21)),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeLiteral (.int (5 : Int)))]) (.ignore 22)),
    (.declare 2 23),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 24)),
    (.perform (.watchMut 6 (0, []) []) 25),
    (.declare 5 26),
    (.declare 6 27),
    (.declare 7 28),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [])) 29)),
    (.eval (.call 6 [(.takeExpr (.call 2 [(.lend (.Owner (0, [])))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (7, [])) 30)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 31)),
    (.perform (.lastMut 6) 32),
    (.openRegion .block 33),
    (.declare 3 34)] ++
    [
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 35)),
    (.openRegion .block 36),
    (.declare 8 37),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (8, [])) 38)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (8, [])) 39)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeMove (8, []))]) (.ignore 40)),
    (.fallTo 41),
    (.fallTo 42),
    (.perform (.watchMut 6 (0, []) []) 43),
    (.perform (.lastMut 6) 44),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 45),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgSliceBoundsBad.evidence = [
    [
    row 1 [off, off, hole, off] [],
    row 2 [off, off, hole, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 13 [off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 10 [off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, hole, onBit] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 14 [off, off, off, off, hole, off, off, off, off] [],
    row 15 [off, off, off, off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 16 [off, off, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [onBit, off, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [onBit, off, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [onBit, off, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [onBit, off, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 21 [onBit, onBit, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [onBit, onBit, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 23 [onBit, onBit, off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 24 [onBit, onBit, onBit, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, onBit, onBit, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 6 (0, []) [])]),
    row 26 [onBit, onBit, onBit, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 6 (0, []) [])]),
    row 27 [onBit, onBit, onBit, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 6 (0, []) [])]),
    row 28 [onBit, onBit, onBit, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 6 (0, []) [])]),
    row 29 [onBit, onBit, onBit, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 6 (0, []) [])])],
    [
    row 46 [off] []],
    [
    row 47 [off, off] []],
    [
    row 48 [] []],
    [
    row 49 [off, onBit] []],
    [
    row 50 [onBit, onBit] []]] := by rfl

theorem request_eq : request OgSliceBoundsBad.ifc OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.main_rows
    OgSliceBoundsBad.start OgSliceBoundsBad.result OgSliceBoundsBad.after := rfl

theorem verdict_type : validate11 OgSliceBoundsBad.g OgSliceBoundsBad.ifc OgSliceBoundsBad.own OgSliceBoundsBad.ph
    OgSliceBoundsBad.evidence 0 OgSliceBoundsBad.start OgSliceBoundsBad.main_rows OgSliceBoundsBad.result OgSliceBoundsBad.after = false :=
  OgSliceBoundsBad.verdict

end Core0.OgSliceBoundsBad.Contracts

namespace Core0.OgSliceParam.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgSliceParam.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, (.record intT intT), intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), intT, intT]), 19),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 34),
    ((OgSpec.descriptor [] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 36),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 37)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 8)),
    (.declare 5 9),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (5, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]) (.test 12 17)),
    (.openRegion .block 13),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (2, [])) 14)),
    (.fallTo 15),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 16)),
    .continueLoop] ++
    [
    (.fallTo 18),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 22)),
    (.declare 1 23),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (1, [])) 24)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 25)),
    (.declare 2 26),
    (.declare 3 27),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 28)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (2, [])) 29)),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.ignore 30)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 31),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgSliceParam.evidence = [
    [
    row 1 [off, off, off, off, (.record off off), off] [],
    row 2 [off, off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [off, off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [off, off, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [off, off, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 6 [off, off, onBit, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 7 [off, off, onBit, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 8 [off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 9 [off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 10 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]] ++
    [
    row 11 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 12 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 17 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 13 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 18 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 14 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 15 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])],
    row 16 [off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 4)])]],
    [
    row 19 [off, (.record off off), off, off] [],
    row 20 [off, (.record off off), off, off] [((.lOpen .block), [])],
    row 21 [off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 24 [onBit, (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 27 [onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 28 [onBit, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 29 [onBit, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [onBit, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 31 [onBit, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 32 [off] []],
    [
    row 33 [off, off] []],
    [
    row 34 [off, onBit] []],
    [
    row 35 [] []],
    [
    row 36 [off, (.record onBit onBit)] []],
    [
    row 37 [off] []]] := by rfl

theorem request_eq : request OgSliceParam.ifc OgSliceParam.own OgSliceParam.ph OgSliceParam.main_rows
    OgSliceParam.start OgSliceParam.result OgSliceParam.after := rfl

theorem verdict_type : validate11 OgSliceParam.g OgSliceParam.ifc OgSliceParam.own OgSliceParam.ph
    OgSliceParam.evidence 0 OgSliceParam.start OgSliceParam.main_rows OgSliceParam.result OgSliceParam.after = true :=
  OgSliceParam.verdict

end Core0.OgSliceParam.Contracts
