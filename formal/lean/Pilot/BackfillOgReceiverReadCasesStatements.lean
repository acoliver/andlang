import Pilot.BackfillOgReceiverReadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgReceiverRead.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgReceiverRead.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, intT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 21),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT]), 25),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT)] (.owned unitT) [intT]), 29),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) []), 36),
    ((OgSpec.descriptor [] (.owned intT) []), 39),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 40),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 41),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 42),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 43)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 4)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 5)),
    (.declare 1 6),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [])) 10)),
    (.declare 3 11),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 13)),
    (.declare 4 14),
    (.declare 5 15),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (5, [])) 16)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 17))] ++
    [
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.ignore 18)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 19),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 20)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22),
    (.declare 1 23),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (1, [])) 24)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 26),
    (.declare 2 27),
    (.eval (.call 8 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 28)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 30),
    (.declare 2 31),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 32)),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 33)),
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeMove (2, []))]) (.ignore 34))] ++
    [
    (.eval (.call 8 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Via 0 [.Snd]) 35)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 37),
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 8 [(.lend (.Via 1 [])), (.lend (.Via 2 []))]))]) (.ignore 38)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgReceiverRead.evidence = [
    [
    row 1 [(.record off off), off, off, off, off, off] [],
    row 2 [(.record off off), off, off, off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit off), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit onBit), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit onBit), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [(.record onBit onBit), onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [(.record onBit onBit), onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record onBit onBit), onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record onBit onBit), onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [(.record onBit onBit), onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 12 [(.record onBit onBit), onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 13 [(.record onBit onBit), onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 14 [(.record onBit onBit), onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 15 [(.record onBit onBit), onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 16 [(.record onBit onBit), onBit, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 17 [(.record onBit onBit), onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 18 [(.record onBit onBit), onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 19 [(.record onBit onBit), onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 20 [(.record onBit onBit), onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 21 [(.record off off), off] [],
    row 22 [(.record off off), off] [((.lOpen .block), [])],
    row 23 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 24 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 25 [(.record off off), off, off] [],
    row 26 [(.record off off), off, off] [((.lOpen .block), [])],
    row 27 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 28 [(.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 29 [(.record off off), off, off] [],
    row 30 [(.record off off), off, off] [((.lOpen .block), [])],
    row 31 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 32 [(.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 33 [(.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 34 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 35 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 36 [(.record off off), off, off] [],
    row 37 [(.record off off), off, off] [((.lOpen .block), [])],
    row 38 [(.record off off), off, off] [((.lOpen .block), [])]],
    [
    row 39 [] []],
    [
    row 40 [off] []],
    [
    row 41 [onBit] []],
    [
    row 42 [off, off] []],
    [
    row 43 [off, onBit] []]] := by rfl

theorem request_eq : request OgReceiverRead.ifc OgReceiverRead.own OgReceiverRead.ph OgReceiverRead.main_rows
    OgReceiverRead.start OgReceiverRead.result OgReceiverRead.after := rfl

theorem verdict_type : validate11 OgReceiverRead.g OgReceiverRead.ifc OgReceiverRead.own OgReceiverRead.ph
    OgReceiverRead.evidence 0 OgReceiverRead.start OgReceiverRead.main_rows OgReceiverRead.result OgReceiverRead.after = true :=
  OgReceiverRead.verdict

end Core0.OgReceiverRead.Contracts

namespace Core0.OgReceiverReadBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgReceiverReadBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), unitT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 15),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT)] (.owned unitT) []), 19),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 26),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 27)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 7)),
    (.perform (.watch 1 (0, [.Fst]) []) 8),
    (.declare 3 9),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 10)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 11)),
    (.perform (.touch 1) 12),
    (.perform (.last 1) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 16),
    (.declare 1 17)] ++
    [
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 20),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst]))]) (.ignore 21)),
    (.eval (.call 7 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Via 0 [.Snd]) 22)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgReceiverReadBad.evidence = [
    [
    row 1 [(.record off off), hole, off, off] [],
    row 2 [(.record off off), hole, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [(.record off off), hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [(.record onBit off), hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [(.record onBit onBit), hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 8 [(.record onBit onBit), hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []),
    row 9 [(.record onBit onBit), hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []),
    row 10 [(.record onBit onBit), hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), [])],
    [
    row 15 [(.record off off), off] [],
    row 16 [(.record off off), off] [((.lOpen .block), [])],
    row 17 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 18 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 19 [(.record off off), off] [],
    row 20 [(.record off off), off] [((.lOpen .block), [])],
    row 21 [(.record off off), off] [((.lOpen .block), [])],
    row 22 [(.record off off), off] [((.lOpen .block), [])]],
    [
    row 23 [] []],
    [
    row 24 [off] []],
    [
    row 25 [onBit] []],
    [
    row 26 [off] []],
    [
    row 27 [off, off] []]] := by rfl

theorem request_eq : request OgReceiverReadBad.ifc OgReceiverReadBad.own OgReceiverReadBad.ph OgReceiverReadBad.main_rows
    OgReceiverReadBad.start OgReceiverReadBad.result OgReceiverReadBad.after := rfl

theorem verdict_type : validate11 OgReceiverReadBad.g OgReceiverReadBad.ifc OgReceiverReadBad.own OgReceiverReadBad.ph
    OgReceiverReadBad.evidence 0 OgReceiverReadBad.start OgReceiverReadBad.main_rows OgReceiverReadBad.result OgReceiverReadBad.after = false :=
  OgReceiverReadBad.verdict

end Core0.OgReceiverReadBad.Contracts

namespace Core0.OgRecursiveList.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRecursiveList.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 6),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 7)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 5)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRecursiveList.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 6 [] []],
    [
    row 7 [off] []]] := by rfl

theorem request_eq : request OgRecursiveList.ifc OgRecursiveList.own OgRecursiveList.ph OgRecursiveList.main_rows
    OgRecursiveList.start OgRecursiveList.result OgRecursiveList.after := rfl

theorem verdict_type : validate11 OgRecursiveList.g OgRecursiveList.ifc OgRecursiveList.own OgRecursiveList.ph
    OgRecursiveList.evidence 0 OgRecursiveList.start OgRecursiveList.main_rows OgRecursiveList.result OgRecursiveList.after = true :=
  OgRecursiveList.verdict

end Core0.OgRecursiveList.Contracts

namespace Core0.OgRefEarlyBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefEarlyBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) intT)), (.byBorrow, intT)] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) intT))] (.owned intT) [intT, unitT, unitT, intT, (.record intT intT), (.record intT intT)]), 3),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned unitT) [intT, unitT, intT]), 37),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) intT), intT, intT, intT, intT]), 53),
    ((OgSpec.descriptor [] (.owned intT) []), 69)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 5 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 6)),
    (.declare 6 7),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 8)),
    (.declare 1 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 10)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 11)),
    (.endChild 12),
    (.fallTo 13),
    (.declare 4 14),
    (.borrow .Shared (.Via 0 []) 15),
    (.borrow .Shared (.Owner (1, [])) 16),
    (.openRegion .block 17)] ++
    [
    (.perform (.inspect (.copyInt (.Owner (5, [.Fst])))) 18),
    (.eval (.call 0 [(.lend (.Via 2 [])), (.lend (.Owner (1, [])))]) (.bindView 19)),
    (.endChild 20),
    (.fallTo 21),
    (.borrow .Shared (.Via 2 []) 22),
    (.borrow .Shared (.Owner (1, [])) 23),
    (.openRegion .block 24),
    (.perform (.inspect (.copyInt (.Owner (6, [.Fst])))) 25),
    (.fallTo 26),
    (.endChild 27),
    (.fallTo 28),
    (.endChild 29),
    (.fallTo 30),
    (.fallTo 31),
    (.endChild 32),
    (.fallTo 33),
    (.endChild 34)] ++
    [
    (.fallTo 35),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [])) 36)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) .give),
    (.openRegion .block 38),
    (.declare 6 39),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 40)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.test 41 46)),
    (.openRegion .block 42),
    (.declare 4 43),
    (.eval (.call 4 []) (.store (.Owner (4, [])) 44)),
    (.perform (.watch 5 (4, []) []) 45),
    (.fallTo 49),
    (.openRegion .block 47),
    (.perform (.watch 5 (6, []) []) 48),
    (.fallTo 49),
    (.perform (.touch 5) 50),
    (.perform (.last 5) 51)] ++
    [
    (.perform (.last 5) 52),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 56)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst, .Snd])) 57)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 58)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 59)),
    (.declare 1 60),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 61)),
    (.declare 2 62),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 63)),
    (.declare 3 64),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (3, [])) 65)),
    (.declare 4 66),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (4, [])) 67)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.lend (.Owner (2, []))), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 68))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefEarlyBad.evidence = [
    [
    row 1 [(.record (.record off off) off), off] [],
    row 2 [(.record (.record off off) off), off] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) off), off, hole, hole, off, (.record off off), (.record off off)] [],
    row 4 [(.record (.record off off) off), off, hole, hole, off, (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) off), off, hole, hole, off, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5)])],
    row 6 [(.record (.record off off) off), off, hole, hole, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 5)])],
    row 7 [(.record (.record off off) off), off, hole, hole, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 8 [(.record (.record off off) off), off, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 9 [(.record (.record off off) off), off, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 10 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 11 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 12 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]] ++
    [
    row 13 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 14 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 15 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 16 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 17 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 18 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 19 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 20 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 21 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 22 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]] ++
    [
    row 23 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 24 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 25 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 26 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 27 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 28 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 29 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 30 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 31 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 32 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]] ++
    [
    row 33 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 34 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 35 [(.record (.record off off) off), onBit, hole, hole, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 36 [(.record (.record off off) off), onBit, hole, hole, onBit, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]],
    [
    row 37 [off, off, off, off, off, hole, off] [],
    row 38 [off, off, off, off, off, hole, off] [((.lOpen .block), [])],
    row 39 [off, off, off, off, off, hole, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 40 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 6)])],
    row 41 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 6)])],
    row 46 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 6)])],
    row 42 [off, off, off, off, off, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 47 [off, off, off, off, off, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 43 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 48 [off, off, off, off, off, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])] (([(5, (.loan (.loc (6, []))))], [(5, [])]), [])] ++
    [
    row 44 [off, off, off, off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 49 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 6)])] (([(5, (.loan (.loc (6, []))))], [(5, [])]), []),
    row 45 [off, off, off, off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])] (([(5, (.loan (.loc (4, []))))], [(5, [])]), []),
    row 50 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 6)])] (([(5, (.loan (.loc (6, []))))], [(5, [])]), []),
    row 51 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 6)])],
    row 52 [off, off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 6)])]],
    [
    row 53 [(.record (.record off off) off), off, off, off, off] [],
    row 54 [(.record (.record off off) off), off, off, off, off] [((.lOpen .block), [])],
    row 55 [(.record (.record off off) off), off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [(.record (.record onBit off) off), off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 57 [(.record (.record onBit onBit) off), off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 58 [(.record (.record onBit onBit) onBit), off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 59 [(.record (.record onBit onBit) onBit), off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 60 [(.record (.record onBit onBit) onBit), off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 61 [(.record (.record onBit onBit) onBit), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 62 [(.record (.record onBit onBit) onBit), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 63 [(.record (.record onBit onBit) onBit), onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [(.record (.record onBit onBit) onBit), onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [(.record (.record onBit onBit) onBit), onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [(.record (.record onBit onBit) onBit), onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [(.record (.record onBit onBit) onBit), onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [(.record (.record onBit onBit) onBit), onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 69 [] []]] := by rfl

theorem request_eq : request OgRefEarlyBad.ifc OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.main_rows
    OgRefEarlyBad.start OgRefEarlyBad.result OgRefEarlyBad.after := rfl

theorem verdict_type : validate11 OgRefEarlyBad.g OgRefEarlyBad.ifc OgRefEarlyBad.own OgRefEarlyBad.ph
    OgRefEarlyBad.evidence 0 OgRefEarlyBad.start OgRefEarlyBad.main_rows OgRefEarlyBad.result OgRefEarlyBad.after = false :=
  OgRefEarlyBad.verdict

end Core0.OgRefEarlyBad.Contracts

namespace Core0.OgRefLater.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefLater.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) intT)), (.byBorrow, intT)] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) intT))] (.owned intT) [intT, unitT, intT, intT, (.record intT intT), intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) intT)]), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 39),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 40),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 41)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 5 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.declare 3 12),
    (.declare 4 13),
    (.borrow .Shared (.Via 0 []) 14),
    (.borrow .Shared (.Owner (1, [])) 15),
    (.openRegion .block 16),
    (.eval (.call 3 [(.lend (.Owner (5, [.Fst]))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.fallTo 18),
    (.endChild 19),
    (.fallTo 20),
    (.endChild 21),
    (.fallTo 22),
    (.eval (.call 4 []) (.store (.Owner (4, [])) 23)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.ignore 24)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Via 0 [.Fst, .Fst]) 25)),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 [.Snd]) 26)),
    (.declare 6 27),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (4, [])))]))]))]) (.store (.Owner (6, [])) 28)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 32)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst, .Snd])) 33)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 34))] ++
    [
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 35)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst, .Fst])))) 36),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefLater.evidence = [
    [
    row 1 [(.record (.record off off) off), off] [],
    row 2 [(.record (.record off off) off), off] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) off), off, hole, off, off, (.record off off), off] [],
    row 4 [(.record (.record off off) off), off, hole, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) off), off, hole, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 5)])],
    row 6 [(.record (.record off off) off), off, hole, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5)])],
    row 7 [(.record (.record off off) off), off, hole, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])],
    row 8 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])],
    row 9 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])],
    row 10 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])],
    row 11 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5)])],
    row 12 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]] ++
    [
    row 13 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 14 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 15 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 16 [(.record (.record off off) off), onBit, hole, off, off, (.record onBit onBit), off] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 17 [(.record (.record off off) off), onBit, hole, onBit, off, (.record onBit onBit), off] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 18 [(.record (.record off off) off), onBit, hole, onBit, off, (.record onBit onBit), off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 19 [(.record (.record off off) off), onBit, hole, onBit, off, (.record onBit onBit), off] [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 20 [(.record (.record off off) off), onBit, hole, onBit, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 21 [(.record (.record off off) off), onBit, hole, onBit, off, (.record onBit onBit), off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 22 [(.record (.record off off) off), onBit, hole, onBit, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]] ++
    [
    row 23 [(.record (.record off off) off), onBit, hole, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 24 [(.record (.record off off) off), onBit, hole, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 25 [(.record (.record off off) off), onBit, hole, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 26 [(.record (.record off off) off), onBit, hole, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 27 [(.record (.record off off) off), onBit, hole, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])],
    row 28 [(.record (.record off off) off), onBit, hole, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 5)])]],
    [
    row 29 [(.record (.record off off) off)] [],
    row 30 [(.record (.record off off) off)] [((.lOpen .block), [])],
    row 31 [(.record (.record off off) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [(.record (.record onBit off) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 33 [(.record (.record onBit onBit) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 34 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 35 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 36 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 37 [off, onBit] []],
    [
    row 38 [] []],
    [
    row 39 [off] []],
    [
    row 40 [off] []],
    [
    row 41 [onBit] []]] := by rfl

theorem request_eq : request OgRefLater.ifc OgRefLater.own OgRefLater.ph OgRefLater.main_rows
    OgRefLater.start OgRefLater.result OgRefLater.after := rfl

theorem verdict_type : validate11 OgRefLater.g OgRefLater.ifc OgRefLater.own OgRefLater.ph
    OgRefLater.evidence 0 OgRefLater.start OgRefLater.main_rows OgRefLater.result OgRefLater.after = true :=
  OgRefLater.verdict

end Core0.OgRefLater.Contracts

namespace Core0.OgRefLaterBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefLaterBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) intT)), (.byBorrow, intT)] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) intT))] (.owned intT) [intT, unitT, intT, (.record intT intT), intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) intT)]), 20),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [] (.owned intT) []), 29)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 4 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.declare 3 12),
    (.borrow .Shared (.Via 0 []) 13),
    (.borrow .Shared (.Owner (1, [])) 14),
    (.openRegion .block 15),
    (.eval (.call 3 [(.lend (.Owner (4, [.Fst]))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Via 2 [.Fst, .Fst]) 17))] ++
    [
    (.declare 5 18),
    (.eval (.call 4 [(.lend (.Owner (4, [.Fst]))), (.lend (.Owner (3, [])))]) (.store (.Owner (5, [])) 19)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 21),
    (.declare 0 22),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 23)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst, .Snd])) 24)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 25)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefLaterBad.evidence = [
    [
    row 1 [(.record (.record off off) off), off] [],
    row 2 [(.record (.record off off) off), off] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) off), off, hole, off, (.record off off), off] [],
    row 4 [(.record (.record off off) off), off, hole, off, (.record off off), off] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) off), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 6 [(.record (.record off off) off), off, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 7 [(.record (.record off off) off), off, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 8 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 9 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 10 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 11 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 12 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 13 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 14 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 15 [(.record (.record off off) off), onBit, hole, off, (.record onBit onBit), off] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 16 [(.record (.record off off) off), onBit, hole, onBit, (.record onBit onBit), off] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 20 [(.record (.record off off) off)] [],
    row 21 [(.record (.record off off) off)] [((.lOpen .block), [])],
    row 22 [(.record (.record off off) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [(.record (.record onBit off) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [(.record (.record onBit onBit) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 26 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 27 [off, onBit] []],
    [
    row 28 [off, off] []],
    [
    row 29 [] []]] := by rfl

theorem request_eq : request OgRefLaterBad.ifc OgRefLaterBad.own OgRefLaterBad.ph OgRefLaterBad.main_rows
    OgRefLaterBad.start OgRefLaterBad.result OgRefLaterBad.after := rfl

theorem verdict_type : validate11 OgRefLaterBad.g OgRefLaterBad.ifc OgRefLaterBad.own OgRefLaterBad.ph
    OgRefLaterBad.evidence 0 OgRefLaterBad.start OgRefLaterBad.main_rows OgRefLaterBad.result OgRefLaterBad.after = false :=
  OgRefLaterBad.verdict

end Core0.OgRefLaterBad.Contracts

namespace Core0.OgRefParam.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefParam.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT))), (.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.view .Shared intT (.default false)) []), 5),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) [intT, intT]), 7),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) [intT, unitT, intT, (.record intT (.record intT unitT)), intT, intT, intT]), 19),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record intT intT)), intT]), 43),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 60),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 61),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 62),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 63),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 65),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 66),
    ((OgSpec.descriptor [] (.owned intT) []), 67),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 68),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record intT unitT)))] (.owned unitT) []), 69)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 8 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd])), (.lend (.Via 1 []))])), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Fst]))]))]))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.returnView 0 [.Fst]),
    (.openRegion .block 8),
    (.declare 2 9),
    (.eval (.call 9 [(.lend (.Via 0 []))]) (.test 10 15)),
    (.openRegion .block 11),
    (.declare 1 12),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 13)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 14)),
    (.fallTo 18),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 17))] ++
    [
    (.fallTo 18),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 20),
    (.declare 4 21),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (4, [])) 22)),
    (.declare 1 23),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 24)),
    (.openRegion (.iter 24 24) 25),
    (.eval (.call 6 [(.lend (.Via 0 [.Snd, .Fst]))]) (.test 26 30)),
    (.openRegion .block 27),
    (.eval (.call 10 [(.lend (.Owner (1, []))), (.takeExpr (.call 2 [(.lend (.Owner (4, [])))]))]) (.store (.Owner (1, [])) 28)),
    (.fallTo 29),
    .continueLoop,
    (.fallTo 31),
    (.declare 3 32),
    (.eval (.call 7 [(.takeExpr (.call 11 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 33)),
    (.declare 5 34)] ++
    [
    (.declare 7 35),
    (.declare 6 36),
    (.borrow .Shared (.Via 0 []) 37),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 38)),
    (.eval (.call 0 [(.lend (.Via 1 [])), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 39)),
    (.endChild 40),
    (.fallTo 41),
    (.eval (.atom (.move (7, []))) (.store (.Owner (5, [])) 42)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 44),
    (.declare 0 45),
    (.eval (.call 12 []) (.store (.Owner (0, [])) 46)),
    (.eval (.call 13 [(.lend (.Owner (0, []))), (.takeExpr (.call 12 []))]) (.ignore 47)),
    (.declare 1 48),
    (.eval (.call 12 []) (.store (.Owner (1, [])) 49)),
    (.eval (.call 14 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (0 : Int)) (.record (.int (5 : Int)) (.unit ()))))]) (.ignore 50)),
    (.eval (.call 14 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))]) (.ignore 51))] ++
    [
    (.declare 2 52),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Fst])) 53)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 54)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [.Snd, .Snd])) 55)),
    (.declare 3 56),
    (.eval (.call 3 [(.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 57)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (2, [.Snd, .Snd])) 58)),
    (.perform (.inspect (.copyInt (.Owner (2, [.Snd, .Snd])))) 59),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefParam.evidence = [
    [
    row 1 [(.record off (.record off off)), off, off] [],
    row 2 [(.record off (.record off off)), off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off (.record off off)), off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [(.record off (.record off off))] [],
    row 6 [(.record off (.record off off))] [((.lOpen .block), [])]],
    [
    row 7 [(.record off (.record off hole)), off, off] [],
    row 8 [(.record off (.record off hole)), off, off] [((.lOpen .block), [])],
    row 9 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 15 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 11 [(.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 16 [(.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 12 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 17 [(.record off (.record off hole)), off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 13 [(.record off (.record off hole)), onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 18 [(.record off (.record off hole)), off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 14 [(.record off (.record off hole)), onBit, onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 19 [(.record off (.record off off)), off, hole, off, (.record off (.record off hole)), off, off, off] [],
    row 20 [(.record off (.record off off)), off, hole, off, (.record off (.record off hole)), off, off, off] [((.lOpen .block), [])],
    row 21 [(.record off (.record off off)), off, hole, off, (.record off (.record off hole)), off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 22 [(.record off (.record off off)), off, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 23 [(.record off (.record off off)), off, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 24 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 25 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 26 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 30 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 27 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), []), ((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 31 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 28 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), []), ((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 32 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 29 [(.record off (.record off off)), onBit, hole, off, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen (.iter 24 24)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 33 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 34 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 35 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 36 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 37 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 38 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 39 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, onBit, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 40 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 41 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 42 [(.record off (.record off off)), onBit, hole, onBit, (.record onBit (.record onBit (.unit true))), onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 43 [off, off, (.record off (.record off off)), off] [],
    row 44 [off, off, (.record off (.record off off)), off] [((.lOpen .block), [])],
    row 45 [off, off, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 46 [onBit, off, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 47 [onBit, off, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 48 [onBit, off, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 53 [off, onBit, (.record onBit (.record off off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [off, off, (.record onBit (.record onBit off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [off, off, (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [off, off, (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [off, off, (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [off, off, (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [off, off, (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 60 [off, off] []],
    [
    row 61 [off] []],
    [
    row 62 [onBit] []],
    [
    row 63 [onBit, onBit] []],
    [
    row 64 [(.record off (.record off hole))] []],
    [
    row 65 [off, onBit] []],
    [
    row 66 [(.record off (.record off off))] []],
    [
    row 67 [] []],
    [
    row 68 [off, onBit] []],
    [
    row 69 [off, (.record onBit (.record onBit (.unit true)))] []]] := by rfl

theorem request_eq : request OgRefParam.ifc OgRefParam.own OgRefParam.ph OgRefParam.main_rows
    OgRefParam.start OgRefParam.result OgRefParam.after := rfl

theorem verdict_type : validate11 OgRefParam.g OgRefParam.ifc OgRefParam.own OgRefParam.ph
    OgRefParam.evidence 0 OgRefParam.start OgRefParam.main_rows OgRefParam.result OgRefParam.after = true :=
  OgRefParam.verdict

end Core0.OgRefParam.Contracts

namespace Core0.OgRefParamBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefParamBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned intT) []), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), intT]), 9),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 27)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.ignore 7)),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 [.Snd]) 8)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 10),
    (.declare 0 11),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 12)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeExpr (.call 6 []))]) (.ignore 13)),
    (.declare 1 14),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Fst])) 15)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (1, [.Snd])) 16)),
    (.declare 2 17)] ++
    [
    (.borrow .Shared (.Owner (1, [])) 18),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 19)),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 20)),
    (.endChild 21),
    (.fallTo 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefParamBad.evidence = [
    [
    row 1 [(.record off off), off, off] [],
    row 2 [(.record off off), off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [(.record off off)] [],
    row 6 [(.record off off)] [((.lOpen .block), [])],
    row 7 [(.record off off)] [((.lOpen .block), [])],
    row 8 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 9 [off, (.record off off), off] [],
    row 10 [off, (.record off off), off] [((.lOpen .block), [])],
    row 11 [off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 15 [off, (.record onBit off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 18 [off, (.record onBit onBit), off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 23 [off, off] []],
    [
    row 24 [off] []],
    [
    row 25 [off, onBit] []],
    [
    row 26 [] []],
    [
    row 27 [off, onBit] []]] := by rfl

theorem request_eq : request OgRefParamBad.ifc OgRefParamBad.own OgRefParamBad.ph OgRefParamBad.main_rows
    OgRefParamBad.start OgRefParamBad.result OgRefParamBad.after := rfl

theorem verdict_type : validate11 OgRefParamBad.g OgRefParamBad.ifc OgRefParamBad.own OgRefParamBad.ph
    OgRefParamBad.evidence 0 OgRefParamBad.start OgRefParamBad.main_rows OgRefParamBad.result OgRefParamBad.after = false :=
  OgRefParamBad.verdict

end Core0.OgRefParamBad.Contracts

namespace Core0.OgRefWatch.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefWatch.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT))), (.byBorrow, intT)] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) (.record intT intT)))] (.owned intT) [intT, intT, unitT, (.record intT intT), intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) (.record intT intT)), (.record intT intT), (.record intT intT)]), 33),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 52),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 53),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 54),
    ((OgSpec.descriptor [] (.owned intT) []), 55),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 56)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 4 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 10)),
    (.declare 5 11),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd, .Fst]))]) (.store (.Owner (5, [])) 12)),
    (.openRegion (.iter 12 12) 13),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (5, [])))]) (.test 14 31)),
    (.openRegion .block 15),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.bindView 16)),
    (.endChild 17)] ++
    [
    (.fallTo 18),
    (.borrow .Shared (.Via 0 []) 19),
    (.borrow .Shared (.Owner (2, [])) 20),
    (.openRegion .block 21),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (1, [])) 22)),
    (.fallTo 23),
    (.endChild 24),
    (.fallTo 25),
    (.endChild 26),
    (.fallTo 27),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Snd])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 [.Snd, .Snd]) 28)),
    (.fallTo 29),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 30)),
    .continueLoop,
    (.fallTo 32),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 34)] ++
    [
    (.declare 0 35),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 36)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst, .Snd])) 37)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Snd, .Fst])) 38)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd, .Snd])) 39)),
    (.declare 1 40),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (1, [])) 41)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (1, [.Fst])) 42)),
    (.eval (.call 6 []) (.store (.Owner (1, [.Snd])) 43)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd, .Fst]))), (.takeMove (1, []))]) (.ignore 44)),
    (.declare 2 45),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 46)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (2, [.Fst])) 47)),
    (.eval (.call 6 []) (.store (.Owner (2, [.Snd])) 48)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd, .Fst]))), (.takeMove (2, []))]) (.ignore 49)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 50)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd, .Snd])))) 51)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefWatch.evidence = [
    [
    row 1 [(.record (.record off off) (.record off off)), off] [],
    row 2 [(.record (.record off off) (.record off off)), off] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) (.record off off)), off, off, hole, (.record off off), off] [],
    row 4 [(.record (.record off off) (.record off off)), off, off, hole, (.record off off), off] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) (.record off off)), off, off, hole, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 6 [(.record (.record off off) (.record off off)), off, off, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 7 [(.record (.record off off) (.record off off)), off, off, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 8 [(.record (.record off off) (.record off off)), onBit, off, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 9 [(.record (.record off off) (.record off off)), onBit, off, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 10 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 11 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 12 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 13 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 14 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 31 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 15 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 32 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 16 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (2, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 16 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lChild .Shared (.param 0 [.Snd]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (2, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 17 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [(.lHidden, []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 18 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 19 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 20 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 21 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 22 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 23 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lChild .Shared (.loc (2, [])) (.mk [] (.loc (2, []))) [(.Shared, (.loc (2, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 24 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 25 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 26 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [(.lHidden, []), ((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 27 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 28 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 29 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 30 [(.record (.record off off) (.record off off)), onBit, onBit, hole, (.record onBit onBit), onBit] [((.lOpen (.iter 12 12)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 33 [(.record (.record off off) (.record off off)), (.record off off), (.record off off)] [],
    row 34 [(.record (.record off off) (.record off off)), (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 35 [(.record (.record off off) (.record off off)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 36 [(.record (.record onBit off) (.record off off)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 37 [(.record (.record onBit onBit) (.record off off)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 38 [(.record (.record onBit onBit) (.record onBit off)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 39 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 40 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 41 [(.record (.record onBit onBit) (.record onBit onBit)), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 42 [(.record (.record onBit onBit) (.record onBit onBit)), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 43 [(.record (.record onBit onBit) (.record onBit onBit)), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 44 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 45 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [(.record (.record onBit onBit) (.record onBit onBit)), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 52 [off] []],
    [
    row 53 [off, off] []],
    [
    row 54 [off, onBit] []],
    [
    row 55 [] []],
    [
    row 56 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgRefWatch.ifc OgRefWatch.own OgRefWatch.ph OgRefWatch.main_rows
    OgRefWatch.start OgRefWatch.result OgRefWatch.after := rfl

theorem verdict_type : validate11 OgRefWatch.g OgRefWatch.ifc OgRefWatch.own OgRefWatch.ph
    OgRefWatch.evidence 0 OgRefWatch.start OgRefWatch.main_rows OgRefWatch.result OgRefWatch.after = true :=
  OgRefWatch.verdict

end Core0.OgRefWatch.Contracts

namespace Core0.OgRefWatchBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgRefWatchBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) intT)), (.byBorrow, intT)] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byMut, (.record (.record intT intT) intT))] (.owned intT) [intT, unitT, (.record intT intT)]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) intT)]), 16),
    ((OgSpec.descriptor [] (.owned intT) []), 23)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 3 5),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.borrow .Shared (.Via 0 []) 12),
    (.borrow .Shared (.Owner (1, [])) 13),
    (.openRegion .block 14),
    (.eval (.atom (.lit (.int (7 : Int)))) (.store (.Via 2 [.Fst, .Fst]) 15)),
    (.eval (.atom (.copyInt (.Owner (3, [.Fst])))) .give),
    (.openRegion .block 17)] ++
    [
    (.declare 0 18),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst, .Fst])) 19)),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst, .Snd])) 20)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 21)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 22)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgRefWatchBad.evidence = [
    [
    row 1 [(.record (.record off off) off), off] [],
    row 2 [(.record (.record off off) off), off] [((.lOpen .block), [])]],
    [
    row 3 [(.record (.record off off) off), off, hole, (.record off off)] [],
    row 4 [(.record (.record off off) off), off, hole, (.record off off)] [((.lOpen .block), [])],
    row 5 [(.record (.record off off) off), off, hole, (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 6 [(.record (.record off off) off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])],
    row 7 [(.record (.record off off) off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [(.record (.record off off) off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [(.record (.record off off) off), onBit, hole, (.record onBit onBit)] [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 [])), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 10 [(.record (.record off off) off), onBit, hole, (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [(.record (.record off off) off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [(.record (.record off off) off), onBit, hole, (.record onBit onBit)] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 13 [(.record (.record off off) off), onBit, hole, (.record onBit onBit)] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 14 [(.record (.record off off) off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 16 [(.record (.record off off) off)] [],
    row 17 [(.record (.record off off) off)] [((.lOpen .block), [])],
    row 18 [(.record (.record off off) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record (.record onBit off) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record (.record onBit onBit) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [(.record (.record onBit onBit) onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 23 [] []]] := by rfl

theorem request_eq : request OgRefWatchBad.ifc OgRefWatchBad.own OgRefWatchBad.ph OgRefWatchBad.main_rows
    OgRefWatchBad.start OgRefWatchBad.result OgRefWatchBad.after := rfl

theorem verdict_type : validate11 OgRefWatchBad.g OgRefWatchBad.ifc OgRefWatchBad.own OgRefWatchBad.ph
    OgRefWatchBad.evidence 0 OgRefWatchBad.start OgRefWatchBad.main_rows OgRefWatchBad.result OgRefWatchBad.after = false :=
  OgRefWatchBad.verdict

end Core0.OgRefWatchBad.Contracts
