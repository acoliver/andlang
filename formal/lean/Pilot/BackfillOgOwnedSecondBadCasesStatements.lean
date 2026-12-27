import Pilot.BackfillOgOwnedSecondBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgOwnedSecondBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOwnedSecondBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) [(.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT intT)) [(.record intT intT), intT]), 6),
    ((OgSpec.descriptor [(.byTake, (.record intT intT)), (.byBorrow, intT), (.byTake, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 12),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT intT), (.record intT intT), (.record intT intT), (.record intT intT)]), 18),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 42),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned (.record intT intT)) []), 43),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 44),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 46),
    ((OgSpec.descriptor [] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 49)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (1, [.Fst])) 4)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) (.store (.Owner (1, [.Snd])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 13),
    (.declare 4 14),
    (.declare 5 15),
    (.eval (.call 8 [(.takeExpr (.call 6 [(.lend (.Owner (0, [.Snd]))), (.lend (.Owner (2, [.Snd])))])), (.takeExpr (.call 7 [(.takeExpr (.call 4 [(.lend (.Via 1 []))]))]))]) (.store (.Owner (5, [])) 16)),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.lend (.Via 3 []))]) (.store (.Owner (4, [])) 17))] ++
    [
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 19),
    (.declare 0 20),
    (.eval (.call 9 []) (.store (.Owner (0, [])) 21)),
    (.declare 2 22),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 23)),
    (.eval (.call 9 []) (.store (.Owner (2, [.Fst])) 24)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [.Snd])) 25)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeMove (2, []))]) (.ignore 26)),
    (.declare 3 27),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 28)),
    (.eval (.call 9 []) (.store (.Owner (3, [.Fst])) 29)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (3, [.Snd])) 30)),
    (.eval (.call 10 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 31)),
    (.declare 1 32),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (1, [])) 33)),
    (.declare 4 34)] ++
    [
    (.declare 5 35),
    (.eval (.call 11 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 36)),
    (.borrow .Shared (.Owner (0, [])) 37),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 38)),
    (.eval (.call 2 [(.takeMove (4, [])), (.lend (.Owner (0, []))), (.takeMove (5, [])), (.lend (.Owner (1, [])))]) (.ignore 39)),
    (.endChild 40),
    (.fallTo 41),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOwnedSecondBad.evidence = [
    [
    row 1 [(.record off off), (.record off off)] [],
    row 2 [(.record off off), (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), (.record onBit off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [(.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, (.record off off), off] [],
    row 7 [off, (.record off off), off] [((.lOpen .block), [])],
    row 8 [off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 10 [off, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 11 [off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 12 [(.record onBit onBit), off, (.record onBit onBit), off, off, off] [],
    row 13 [(.record onBit onBit), off, (.record onBit onBit), off, off, off] [((.lOpen .block), [])],
    row 14 [(.record onBit onBit), off, (.record onBit onBit), off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 15 [(.record onBit onBit), off, (.record onBit onBit), off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])],
    row 16 [(.record onBit onBit), off, (.record onBit onBit), off, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])],
    row 17 [(.record onBit onBit), off, (.record onBit onBit), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])]],
    [
    row 18 [off, off, (.record off off), (.record off off), (.record off off), (.record off off)] [],
    row 19 [off, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 20 [off, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [onBit, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [onBit, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 23 [onBit, off, (.record onBit onBit), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 24 [onBit, off, (.record onBit onBit), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 25 [onBit, off, (.record onBit onBit), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 26 [onBit, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 27 [onBit, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]] ++
    [
    row 28 [onBit, off, (.record off off), (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 29 [onBit, off, (.record off off), (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 30 [onBit, off, (.record off off), (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 31 [onBit, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 32 [onBit, off, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 33 [onBit, onBit, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 34 [onBit, onBit, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 35 [onBit, onBit, (.record off off), (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 36 [onBit, onBit, (.record off off), (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 37 [onBit, onBit, (.record off off), (.record off off), (.record onBit onBit), (.record off off)] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]],
    [
    row 42 [off] []],
    [
    row 43 [off, off] []],
    [
    row 44 [off, off] []],
    [
    row 45 [onBit] []],
    [
    row 46 [onBit, onBit] []],
    [
    row 47 [] []],
    [
    row 48 [off, (.record onBit onBit)] []],
    [
    row 49 [off] []]] := by rfl

theorem request_eq : request OgOwnedSecondBad.ifc OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.main_rows
    OgOwnedSecondBad.start OgOwnedSecondBad.result OgOwnedSecondBad.after := rfl

theorem verdict_type : validate11 OgOwnedSecondBad.g OgOwnedSecondBad.ifc OgOwnedSecondBad.own OgOwnedSecondBad.ph
    OgOwnedSecondBad.evidence 0 OgOwnedSecondBad.start OgOwnedSecondBad.main_rows OgOwnedSecondBad.result OgOwnedSecondBad.after = false :=
  OgOwnedSecondBad.verdict

end Core0.OgOwnedSecondBad.Contracts

namespace Core0.OgPairAlias.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairAlias.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 18),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 19)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (3, []) []) 7),
    (.perform (.watch 1 (0, []) []) 8),
    (.perform (.alias 2 1) 9),
    (.perform (.watch 1 (3, []) []) 10),
    (.perform (.touch 2) 11),
    (.perform (.last 2) 12),
    (.perform (.touch 1) 13),
    (.perform (.last 1) 14),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 15)),
    (.perform (.last 1) 16),
    (.perform (.last 2) 17)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairAlias.evidence = [
    [
    row 1 [off, hole, hole, off] [],
    row 2 [off, hole, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 8 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 10 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, [])))), (2, (.loan (.loc (0, []))))], [(1, []), (2, [])]), [])] ++
    [
    row 11 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, [])))), (2, (.loan (.loc (0, []))))], [(1, []), (2, [])]), []),
    row 12 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 13 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 14 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 15 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 16 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 17 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]],
    [
    row 18 [] []],
    [
    row 19 [off] []]] := by rfl

theorem request_eq : request OgPairAlias.ifc OgPairAlias.own OgPairAlias.ph OgPairAlias.main_rows
    OgPairAlias.start OgPairAlias.result OgPairAlias.after := rfl

theorem verdict_type : validate11 OgPairAlias.g OgPairAlias.ifc OgPairAlias.own OgPairAlias.ph
    OgPairAlias.evidence 0 OgPairAlias.start OgPairAlias.main_rows OgPairAlias.result OgPairAlias.after = true :=
  OgPairAlias.verdict

end Core0.OgPairAlias.Contracts

namespace Core0.OgPairArgument.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairArgument.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned intT) []), 7),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT]), 10),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 18),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 19),
    ((OgSpec.descriptor [] (.owned intT) []), 20)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 5 []) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 11),
    (.declare 0 12),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 13)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 14)),
    (.declare 1 15),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 16)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 17))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairArgument.evidence = [
    [
    row 1 [(.record off off), off, off, off] [],
    row 2 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 5 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 7 [(.record off off)] [],
    row 8 [(.record off off)] [((.lOpen .block), [])],
    row 9 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 10 [(.record off off), off] [],
    row 11 [(.record off off), off] [((.lOpen .block), [])],
    row 12 [(.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 18 [off] []],
    [
    row 19 [off, off] []],
    [
    row 20 [] []]] := by rfl

theorem request_eq : request OgPairArgument.ifc OgPairArgument.own OgPairArgument.ph OgPairArgument.main_rows
    OgPairArgument.start OgPairArgument.result OgPairArgument.after := rfl

theorem verdict_type : validate11 OgPairArgument.g OgPairArgument.ifc OgPairArgument.own OgPairArgument.ph
    OgPairArgument.evidence 0 OgPairArgument.start OgPairArgument.main_rows OgPairArgument.result OgPairArgument.after = true :=
  OgPairArgument.verdict

end Core0.OgPairArgument.Contracts

namespace Core0.OgPairArgumentBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairArgumentBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned intT) []), 7),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT]), 10),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 21),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 22),
    ((OgSpec.descriptor [] (.owned intT) []), 23)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 5 []) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 11),
    (.declare 0 12),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 13)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 14)),
    (.declare 1 15),
    (.borrow .Shared (.Owner (0, [])) 16),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 17))] ++
    [
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 18)),
    (.endChild 19),
    (.fallTo 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairArgumentBad.evidence = [
    [
    row 1 [(.record off off), off, off, off] [],
    row 2 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 5 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 7 [(.record off off)] [],
    row 8 [(.record off off)] [((.lOpen .block), [])],
    row 9 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 10 [(.record off off), off] [],
    row 11 [(.record off off), off] [((.lOpen .block), [])],
    row 12 [(.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [(.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 21 [off] []],
    [
    row 22 [off, off] []],
    [
    row 23 [] []]] := by rfl

theorem request_eq : request OgPairArgumentBad.ifc OgPairArgumentBad.own OgPairArgumentBad.ph OgPairArgumentBad.main_rows
    OgPairArgumentBad.start OgPairArgumentBad.result OgPairArgumentBad.after := rfl

theorem verdict_type : validate11 OgPairArgumentBad.g OgPairArgumentBad.ifc OgPairArgumentBad.own OgPairArgumentBad.ph
    OgPairArgumentBad.evidence 0 OgPairArgumentBad.start OgPairArgumentBad.main_rows OgPairArgumentBad.result OgPairArgumentBad.after = false :=
  OgPairArgumentBad.verdict

end Core0.OgPairArgumentBad.Contracts

namespace Core0.OgPairArgumentClosure.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairArgumentClosure.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 23)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 6)),
    (.perform (.watchMut 4 (0, []) []) 7),
    (.borrow .Shared (.Owner (1, [])) 8),
    (.perform (.lastMut 4) 9),
    (.openRegion .block 10),
    (.declare 2 11),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 12)),
    (.openRegion .block 13),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 14)),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.ignore 15)),
    (.fallTo 16),
    (.fallTo 17)] ++
    [
    (.endChild 18),
    (.fallTo 19),
    (.perform (.watchMut 4 (0, []) []) 20),
    (.perform (.lastMut 4) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairArgumentClosure.evidence = [
    [
    row 1 [off, off, off, hole] [],
    row 2 [off, off, off, hole] [((.lOpen .block), [])],
    row 3 [off, off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 6 [onBit, onBit, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [onBit, onBit, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 4 (0, []) [])]),
    row 8 [onBit, onBit, off, hole] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 4 (0, []) [])]),
    row 9 [onBit, onBit, off, hole] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [onBit, onBit, off, hole] [((.lOpen .block), []), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [onBit, onBit, off, hole] [((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [onBit, onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [onBit, onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [onBit, onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 15 [onBit, onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [onBit, onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 2)]), ((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [onBit, onBit, off, hole] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 18 [onBit, onBit, off, hole] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 19 [onBit, onBit, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 20 [onBit, onBit, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 4 (0, []) [])])] ++
    [
    row 21 [onBit, onBit, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 22 [] []],
    [
    row 23 [off] []]] := by rfl

theorem request_eq : request OgPairArgumentClosure.ifc OgPairArgumentClosure.own OgPairArgumentClosure.ph OgPairArgumentClosure.main_rows
    OgPairArgumentClosure.start OgPairArgumentClosure.result OgPairArgumentClosure.after := rfl

theorem verdict_type : validate11 OgPairArgumentClosure.g OgPairArgumentClosure.ifc OgPairArgumentClosure.own OgPairArgumentClosure.ph
    OgPairArgumentClosure.evidence 0 OgPairArgumentClosure.start OgPairArgumentClosure.main_rows OgPairArgumentClosure.result OgPairArgumentClosure.after = true :=
  OgPairArgumentClosure.verdict

end Core0.OgPairArgumentClosure.Contracts

namespace Core0.OgPairArgumentClosureBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairArgumentClosureBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 20),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 21)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 3 (0, []) []) 5),
    (.borrow .Shared (.Owner (0, [])) 6),
    (.perform (.lastMut 3) 7),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.copyInt (.Owner (0, [])))) (.store (.Owner (1, [])) 10)),
    (.openRegion .block 11),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 12)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.ignore 13)),
    (.fallTo 14),
    (.fallTo 15),
    (.endChild 16),
    (.fallTo 17)] ++
    [
    (.perform (.watchMut 3 (0, []) []) 18),
    (.perform (.lastMut 3) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairArgumentClosureBad.evidence = [
    [
    row 1 [off, off, hole] [],
    row 2 [off, off, hole] [((.lOpen .block), [])],
    row 3 [off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off, hole] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 20 [] []],
    [
    row 21 [off] []]] := by rfl

theorem request_eq : request OgPairArgumentClosureBad.ifc OgPairArgumentClosureBad.own OgPairArgumentClosureBad.ph OgPairArgumentClosureBad.main_rows
    OgPairArgumentClosureBad.start OgPairArgumentClosureBad.result OgPairArgumentClosureBad.after := rfl

theorem verdict_type : validate11 OgPairArgumentClosureBad.g OgPairArgumentClosureBad.ifc OgPairArgumentClosureBad.own OgPairArgumentClosureBad.ph
    OgPairArgumentClosureBad.evidence 0 OgPairArgumentClosureBad.start OgPairArgumentClosureBad.main_rows OgPairArgumentClosureBad.result OgPairArgumentClosureBad.after = false :=
  OgPairArgumentClosureBad.verdict

end Core0.OgPairArgumentClosureBad.Contracts

namespace Core0.OgPairArgumentTake.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairArgumentTake.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) [intT]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT), intT]), 11),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [] (.owned intT) []), 27)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst])))]) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 0 13),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 14)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 15)),
    (.declare 1 16),
    (.eval (.call 5 []) (.store (.Owner (1, [.Fst])) 17))] ++
    [
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Snd])) 18)),
    (.declare 2 19),
    (.borrow .Shared (.Owner (0, [])) 20),
    (.eval (.call 1 [(.takeMove (1, []))]) (.store (.Owner (2, [])) 21)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 22)),
    (.endChild 23),
    (.fallTo 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairArgumentTake.evidence = [
    [
    row 1 [(.record off off), off, off, off] [],
    row 2 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 5 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 7 [(.record onBit onBit), off] [],
    row 8 [(.record onBit onBit), off] [((.lOpen .block), [])],
    row 9 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 10 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 11 [(.record off off), (.record off off), off] [],
    row 12 [(.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 13 [(.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [(.record onBit onBit), (.record onBit off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 18 [(.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 19 [(.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 20 [(.record onBit onBit), (.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 21 [(.record onBit onBit), (.record off off), onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 22 [(.record onBit onBit), (.record off off), onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 23 [(.record onBit onBit), (.record off off), onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 24 [(.record onBit onBit), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 25 [off] []],
    [
    row 26 [off, off] []],
    [
    row 27 [] []]] := by rfl

theorem request_eq : request OgPairArgumentTake.ifc OgPairArgumentTake.own OgPairArgumentTake.ph OgPairArgumentTake.main_rows
    OgPairArgumentTake.start OgPairArgumentTake.result OgPairArgumentTake.after := rfl

theorem verdict_type : validate11 OgPairArgumentTake.g OgPairArgumentTake.ifc OgPairArgumentTake.own OgPairArgumentTake.ph
    OgPairArgumentTake.evidence 0 OgPairArgumentTake.start OgPairArgumentTake.main_rows OgPairArgumentTake.result OgPairArgumentTake.after = true :=
  OgPairArgumentTake.verdict

end Core0.OgPairArgumentTake.Contracts

namespace Core0.OgPairArgumentTakeBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairArgumentTakeBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) [intT]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT]), 11),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 23),
    ((OgSpec.descriptor [] (.owned intT) []), 24)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst])))]) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 0 13),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 14)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 15)),
    (.declare 1 16),
    (.borrow .Shared (.Owner (0, [])) 17)] ++
    [
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 18)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 19)),
    (.endChild 20),
    (.fallTo 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairArgumentTakeBad.evidence = [
    [
    row 1 [(.record off off), off, off, off] [],
    row 2 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 5 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 7 [(.record onBit onBit), off] [],
    row 8 [(.record onBit onBit), off] [((.lOpen .block), [])],
    row 9 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 10 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 11 [(.record off off), off] [],
    row 12 [(.record off off), off] [((.lOpen .block), [])],
    row 13 [(.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [(.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 22 [off] []],
    [
    row 23 [off, off] []],
    [
    row 24 [] []]] := by rfl

theorem request_eq : request OgPairArgumentTakeBad.ifc OgPairArgumentTakeBad.own OgPairArgumentTakeBad.ph OgPairArgumentTakeBad.main_rows
    OgPairArgumentTakeBad.start OgPairArgumentTakeBad.result OgPairArgumentTakeBad.after := rfl

theorem verdict_type : validate11 OgPairArgumentTakeBad.g OgPairArgumentTakeBad.ifc OgPairArgumentTakeBad.own OgPairArgumentTakeBad.ph
    OgPairArgumentTakeBad.evidence 0 OgPairArgumentTakeBad.start OgPairArgumentTakeBad.main_rows OgPairArgumentTakeBad.result OgPairArgumentTakeBad.after = false :=
  OgPairArgumentTakeBad.verdict

end Core0.OgPairArgumentTakeBad.Contracts

namespace Core0.OgPairBackEdge.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairBackEdge.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 26)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (4, [])) 11)),
    (.openRegion (.iter 11 11) 12),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 13 18)),
    (.openRegion .block 14),
    (.perform (.touch 1) 15),
    (.fallTo 16),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 17))] ++
    [
    .continueLoop,
    (.fallTo 19),
    (.perform (.last 1) 20),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.perform (.last 1) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairBackEdge.evidence = [
    [
    row 1 [off, hole, off, off, off] [],
    row 2 [off, hole, off, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 8 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 10 [onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 12 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 13 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 18 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 14 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 19 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 20 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 16 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 21 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 17 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 22 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 23 [] []],
    [
    row 24 [off, onBit] []],
    [
    row 25 [off, off] []],
    [
    row 26 [off] []]] := by rfl

theorem request_eq : request OgPairBackEdge.ifc OgPairBackEdge.own OgPairBackEdge.ph OgPairBackEdge.main_rows
    OgPairBackEdge.start OgPairBackEdge.result OgPairBackEdge.after := rfl

theorem verdict_type : validate11 OgPairBackEdge.g OgPairBackEdge.ifc OgPairBackEdge.own OgPairBackEdge.ph
    OgPairBackEdge.evidence 0 OgPairBackEdge.start OgPairBackEdge.main_rows OgPairBackEdge.result OgPairBackEdge.after = true :=
  OgPairBackEdge.verdict

end Core0.OgPairBackEdge.Contracts

namespace Core0.OgPairBackEdgeBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgPairBackEdgeBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 26)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (4, [])) 11)),
    (.openRegion (.iter 11 11) 12),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 13 19)),
    (.openRegion .block 14),
    (.perform (.touch 1) 15),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 16)),
    (.fallTo 17)] ++
    [
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 18)),
    .continueLoop,
    (.fallTo 20),
    (.perform (.last 1) 21),
    (.perform (.last 1) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgPairBackEdgeBad.evidence = [
    [
    row 1 [off, hole, off, off, off] [],
    row 2 [off, hole, off, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 8 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 10 [onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 12 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 13 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 19 [onBit, hole, onBit, onBit, onBit] [((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 14 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 20 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 21 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])],
    row 22 [onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 23 [] []],
    [
    row 24 [off] []],
    [
    row 25 [off, onBit] []],
    [
    row 26 [off, off] []]] := by rfl

theorem request_eq : request OgPairBackEdgeBad.ifc OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.main_rows
    OgPairBackEdgeBad.start OgPairBackEdgeBad.result OgPairBackEdgeBad.after := rfl

theorem verdict_type : validate11 OgPairBackEdgeBad.g OgPairBackEdgeBad.ifc OgPairBackEdgeBad.own OgPairBackEdgeBad.ph
    OgPairBackEdgeBad.evidence 0 OgPairBackEdgeBad.start OgPairBackEdgeBad.main_rows OgPairBackEdgeBad.result OgPairBackEdgeBad.after = false :=
  OgPairBackEdgeBad.verdict

end Core0.OgPairBackEdgeBad.Contracts
