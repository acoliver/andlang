import Pilot.BackfillOgElementStoreBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgElementStoreBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementStoreBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, (.record intT intT), intT, (.record intT intT), (.record intT intT)]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 24),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 25)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.declare 4 7),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 8)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [.Fst])) 9)),
    (.eval (.call 1 []) (.store (.Owner (4, [.Snd])) 10)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 11)),
    (.perform (.watch 1 (0, []) []) 12),
    (.declare 2 13),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [.Fst])) 14)),
    (.eval (.call 1 []) (.store (.Owner (2, [.Snd])) 15)),
    (.declare 5 16),
    (.eval (.atom (.move (2, []))) (.store (.Owner (5, [])) 17))] ++
    [
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 18),
    (.eval (.call 3 [(.takeMove (5, []))]) (.store (.Owner (0, [])) 19)),
    (.perform (.touch 1) 20),
    (.perform (.last 1) 21),
    (.perform (.last 1) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementStoreBad.evidence = [
    [
    row 1 [off, hole, (.record off off), off, (.record off off), (.record off off)] [],
    row 2 [off, hole, (.record off off), off, (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 3 [off, hole, (.record off off), off, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, (.record off off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, (.record off off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, (.record off off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, (.record off off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 8 [onBit, hole, (.record off off), onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 9 [onBit, hole, (.record off off), onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 10 [onBit, hole, (.record off off), onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 11 [onBit, hole, (.record off off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 12 [onBit, hole, (.record off off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 13 [onBit, hole, (.record off off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 14 [onBit, hole, (.record onBit off), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, (.record onBit onBit), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, (.record onBit onBit), onBit, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, (.record off off), onBit, (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 18 [onBit, hole, (.record off off), onBit, (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 23 [] []],
    [
    row 24 [off, (.record onBit onBit)] []],
    [
    row 25 [(.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgElementStoreBad.ifc OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.main_rows
    OgElementStoreBad.start OgElementStoreBad.result OgElementStoreBad.after := rfl

theorem verdict_type : validate11 OgElementStoreBad.g OgElementStoreBad.ifc OgElementStoreBad.own OgElementStoreBad.ph
    OgElementStoreBad.evidence 0 OgElementStoreBad.start OgElementStoreBad.main_rows OgElementStoreBad.result OgElementStoreBad.after = false :=
  OgElementStoreBad.verdict

end Core0.OgElementStoreBad.Contracts

namespace Core0.OgElementWriteBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementWriteBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, (.record intT intT), intT, intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 37)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int))))]) (.ignore 7)),
    (.declare 3 8),
    (.perform (.inspect (.copyInt (.Via 0 []))) 9),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.test 10 17)),
    (.openRegion .block 11),
    (.eval (.call 0 [(.takeMove (1, []))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 14)),
    (.fallTo 15),
    (.fallTo 26),
    (.fallTo 17)] ++
    [
    (.openRegion .block 18),
    (.declare 4 19),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (4, [])) 20)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 21),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 22)),
    (.declare 2 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 24)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (3, [])) 25)),
    (.fallTo 26),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 28),
    (.declare 0 29),
    (.declare 1 30),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [])) 31)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 32)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 33),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementWriteBad.evidence = [
    [
    row 1 [onBit] [],
    row 2 [onBit] [((.lOpen .block), [])]],
    [
    row 3 [off, off, (.record off off), off, off] [],
    row 4 [off, off, (.record off off), off, off] [((.lOpen .block), [])],
    row 5 [off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 9 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 10 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 17 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 11 [off, onBit, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 18 [off, onBit, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 12 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 16 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 19 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 13 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 17 [off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 20 [off, onBit, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 14 [off, off, (.record off off), onBit, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 18 [off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 21 [off, onBit, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 15 [off, off, (.record off off), onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 19 [off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 22 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 26 [off, off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 20 [off, off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 23 [off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 24 [off, onBit, (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 25 [off, onBit, (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 26 [off, onBit, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]],
    [
    row 27 [off, off] [],
    row 28 [off, off] [((.lOpen .block), [])],
    row 29 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 34 [] []],
    [
    row 35 [off, (.record onBit onBit)] []],
    [
    row 36 [off, onBit] []],
    [
    row 37 [off] []]] := by rfl

theorem request_eq : request OgElementWriteBad.ifc OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.main_rows
    OgElementWriteBad.start OgElementWriteBad.result OgElementWriteBad.after := rfl

theorem verdict_type : validate11 OgElementWriteBad.g OgElementWriteBad.ifc OgElementWriteBad.own OgElementWriteBad.ph
    OgElementWriteBad.evidence 0 OgElementWriteBad.start OgElementWriteBad.main_rows OgElementWriteBad.result OgElementWriteBad.after = false :=
  OgElementWriteBad.verdict

end Core0.OgElementWriteBad.Contracts

namespace Core0.OgEnumCopy.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgEnumCopy.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT (.record (.record intT intT) intT))), intT, intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record (.record intT intT) intT))))] (.owned intT) []), 28)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.unit ()) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 5)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 6 8)),
    (.openRegion .block 7),
    (.fallTo 24),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 9 18)),
    (.openRegion .block 10),
    (.declare 1 11),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst, .Fst])))) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst, .Snd])))) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))))))) (.store (.Owner (0, [])) 15)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 16),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 17)] ++
    [
    (.fallTo 24),
    (.openRegion .block 19),
    (.perform (.watch 4 (0, [.Snd, .Snd, .Snd]) []) 20),
    (.perform (.touch 4) 21),
    (.perform (.last 4) 22),
    (.perform (.last 4) 23),
    (.fallTo 24),
    (.perform (.last 4) 25),
    (.perform (.last 4) 26),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgEnumCopy.evidence = [
    [
    row 1 [(.record off (.record hole (.record (.record off off) off))), off, off, hole] [],
    row 2 [(.record off (.record hole (.record (.record off off) off))), off, off, hole] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record (.record off off) off))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 24 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 25 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(4, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(4, [])]), []),
    row 26 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), onBit, off, hole] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(4, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(4, [])]), []),
    row 13 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), onBit, off, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 22 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 23 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), off, off, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 27 [] []],
    [
    row 28 [(.record off (.record hole (.record (.record off off) off)))] []]] := by rfl

theorem request_eq : request OgEnumCopy.ifc OgEnumCopy.own OgEnumCopy.ph OgEnumCopy.main_rows
    OgEnumCopy.start OgEnumCopy.result OgEnumCopy.after := rfl

theorem verdict_type : validate11 OgEnumCopy.g OgEnumCopy.ifc OgEnumCopy.own OgEnumCopy.ph
    OgEnumCopy.evidence 0 OgEnumCopy.start OgEnumCopy.main_rows OgEnumCopy.result OgEnumCopy.after = true :=
  OgEnumCopy.verdict

end Core0.OgEnumCopy.Contracts

namespace Core0.OgEnumView.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgEnumView.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT (.record (.record intT intT) intT))), unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 18),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record (.record intT intT) intT))))] (.owned intT) []), 19)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.unit ()) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 5)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 6 13)),
    (.openRegion .block 7),
    (.perform (.watch 2 (0, [.Snd, .Snd, .Snd]) []) 8),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))))))) (.store (.Owner (0, [])) 9)),
    (.perform (.touch 2) 10),
    (.perform (.last 2) 11),
    (.perform (.last 2) 12),
    (.fallTo 15),
    (.openRegion .block 14),
    (.fallTo 15),
    (.perform (.last 2) 16),
    (.perform (.last 2) 17)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgEnumView.evidence = [
    [
    row 1 [(.record off (.record hole (.record (.record off off) off))), hole] [],
    row 2 [(.record off (.record hole (.record (.record off off) off))), hole] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record (.record off off) off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(2, [])]), [])] ++
    [
    row 15 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record onBit (.record (.unit true) (.record (.record onBit onBit) onBit))), hole] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 18 [] []],
    [
    row 19 [(.record off (.record hole (.record (.record off off) off)))] []]] := by rfl

theorem request_eq : request OgEnumView.ifc OgEnumView.own OgEnumView.ph OgEnumView.main_rows
    OgEnumView.start OgEnumView.result OgEnumView.after := rfl

theorem verdict_type : validate11 OgEnumView.g OgEnumView.ifc OgEnumView.own OgEnumView.ph
    OgEnumView.evidence 0 OgEnumView.start OgEnumView.main_rows OgEnumView.result OgEnumView.after = false :=
  OgEnumView.verdict

end Core0.OgEnumView.Contracts

namespace Core0.OgFieldIndex.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFieldIndex.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, (.record intT intT))] (.owned intT) [(.record intT intT), intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byMut, intT)] (.owned unitT) [intT, intT, (.record intT intT), intT]), 7),
    ((OgSpec.descriptor [(.byMut, intT), (.byMut, (.record intT intT))] (.owned unitT) []), 26),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), intT, intT, (.record intT intT), (.record intT intT), (.record intT intT)]), 31),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 60),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 61),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 62),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 63),
    ((OgSpec.descriptor [] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 65)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 4)),
    (.declare 3 5),
    (.eval (.call 4 [(.lend (.Owner (2, [.Snd]))), (.lend (.Owner (2, [.Snd])))]) (.store (.Owner (3, [])) 6)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 10)),
    (.declare 5 11),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 12)),
    (.declare 3 13),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 14)),
    (.openRegion (.iter 14 14) 15),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeExpr (.call 5 [(.lend (.Via 1 []))]))]) (.test 16 24)),
    (.openRegion .block 17)] ++
    [
    (.declare 6 18),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 19)),
    (.eval (.atom (.copyInt (.Owner (5, [.Snd])))) (.store (.Owner (6, [])) 20)),
    (.eval (.call 7 [(.lend (.Via 2 [])), (.takeMove (6, []))]) (.ignore 21)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 22)),
    (.fallTo 23),
    .continueLoop,
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 27),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Via 1 [.Fst]) 28)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 []) 29)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (2 : Int)))]) (.store (.Via 0 []) 30)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 32),
    (.declare 0 33),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 34))] ++
    [
    (.declare 5 35),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 36)),
    (.eval (.call 8 []) (.store (.Owner (5, [.Fst])) 37)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [.Snd])) 38)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 39)),
    (.declare 6 40),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 41)),
    (.eval (.call 8 []) (.store (.Owner (6, [.Fst])) 42)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (6, [.Snd])) 43)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 44)),
    (.declare 1 45),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (0 : Int))))) (.store (.Owner (1, [])) 46)),
    (.declare 2 47),
    (.eval (.call 8 []) (.store (.Owner (2, [])) 48)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 49)),
    (.declare 3 50),
    (.eval (.call 8 []) (.store (.Owner (3, [])) 51))] ++
    [
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.ignore 52)),
    (.declare 4 53),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [.Fst])) 54)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (4, [.Snd])) 55)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.ignore 56)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 57)),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 58),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 59),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFieldIndex.evidence = [
    [
    row 1 [off, (.record off off), (.record off off), off] [],
    row 2 [off, (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 3 [off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [off, (.record off off), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 7 [off, off, off, off, off, (.record off off), off] [],
    row 8 [off, off, off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 9 [off, off, off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 10 [off, off, off, off, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 11 [off, off, off, off, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])],
    row 12 [off, off, off, off, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])],
    row 13 [off, off, off, off, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 14 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 15 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 16 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]] ++
    [
    row 24 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 17 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), []), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 25 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 18 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 19 [off, off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 20 [off, off, off, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 21 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 22 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])],
    row 23 [off, off, off, onBit, onBit, (.record onBit onBit), off] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]],
    [
    row 26 [off, (.record off off)] [],
    row 27 [off, (.record off off)] [((.lOpen .block), [])],
    row 28 [off, (.record off off)] [((.lOpen .block), [])],
    row 29 [off, (.record off off)] [((.lOpen .block), [])],
    row 30 [off, (.record off off)] [((.lOpen .block), [])]],
    [
    row 31 [off, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [],
    row 32 [off, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 33 [off, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 34 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 35 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 36 [onBit, (.record off off), off, off, (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 37 [onBit, (.record off off), off, off, (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 38 [onBit, (.record off off), off, off, (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 39 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 40 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]] ++
    [
    row 41 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 42 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 43 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 44 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 45 [onBit, (.record off off), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 46 [onBit, (.record onBit onBit), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 47 [onBit, (.record onBit onBit), off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 48 [onBit, (.record onBit onBit), onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 49 [onBit, (.record onBit onBit), onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 50 [onBit, (.record onBit onBit), onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]] ++
    [
    row 51 [onBit, (.record onBit onBit), onBit, onBit, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 52 [onBit, (.record onBit onBit), onBit, onBit, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 53 [onBit, (.record onBit onBit), onBit, onBit, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 54 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 55 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 56 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 57 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 58 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 59 [onBit, (.record onBit onBit), onBit, onBit, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]],
    [
    row 60 [off, off] []],
    [
    row 61 [off] []],
    [
    row 62 [off, onBit] []],
    [
    row 63 [off, onBit] []],
    [
    row 64 [] []],
    [
    row 65 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgFieldIndex.ifc OgFieldIndex.own OgFieldIndex.ph OgFieldIndex.main_rows
    OgFieldIndex.start OgFieldIndex.result OgFieldIndex.after := rfl

theorem verdict_type : validate11 OgFieldIndex.g OgFieldIndex.ifc OgFieldIndex.own OgFieldIndex.ph
    OgFieldIndex.evidence 0 OgFieldIndex.start OgFieldIndex.main_rows OgFieldIndex.result OgFieldIndex.after = true :=
  OgFieldIndex.verdict

end Core0.OgFieldIndex.Contracts

namespace Core0.OgFieldIndexBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFieldIndexBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT, unitT, intT, (.record intT intT), intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT)]), 18),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 24),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 25),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 26)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.declare 4 7),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 8)),
    (.eval (.call 2 []) (.store (.Owner (4, [.Fst])) 9)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [.Snd])) 10)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 11)),
    (.perform (.watch 2 (1, []) []) 12),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.ignore 13)),
    (.declare 5 14),
    (.perform (.touch 2) 15),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 16)),
    (.perform (.last 2) 17)] ++
    [
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 19),
    (.declare 0 20),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (0, [])) 21)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 22)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFieldIndexBad.evidence = [
    [
    row 1 [(.record off off), off, hole, off, (.record off off), off] [],
    row 2 [(.record off off), off, hole, off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [(.record off off), off, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [(.record off off), off, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [(.record off off), onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [(.record off off), onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])],
    row 8 [(.record off off), onBit, hole, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])],
    row 9 [(.record off off), onBit, hole, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])],
    row 10 [(.record off off), onBit, hole, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 11 [(.record off off), onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])],
    row 12 [(.record off off), onBit, hole, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])],
    [
    row 18 [(.record off off)] [],
    row 19 [(.record off off)] [((.lOpen .block), [])],
    row 20 [(.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 23 [] []],
    [
    row 24 [off, (.record onBit onBit)] []],
    [
    row 25 [off] []],
    [
    row 26 [off] []]] := by rfl

theorem request_eq : request OgFieldIndexBad.ifc OgFieldIndexBad.own OgFieldIndexBad.ph OgFieldIndexBad.main_rows
    OgFieldIndexBad.start OgFieldIndexBad.result OgFieldIndexBad.after := rfl

theorem verdict_type : validate11 OgFieldIndexBad.g OgFieldIndexBad.ifc OgFieldIndexBad.own OgFieldIndexBad.ph
    OgFieldIndexBad.evidence 0 OgFieldIndexBad.start OgFieldIndexBad.main_rows OgFieldIndexBad.result OgFieldIndexBad.after = false :=
  OgFieldIndexBad.verdict

end Core0.OgFieldIndexBad.Contracts

namespace Core0.OgFlow.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFlow.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 29)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (0, [])) 8)),
    (.declare 1 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (3 : Int)))])), (.takeExpr (.call 3 [(.lend (.Owner (0, [.Snd]))), (.takeLiteral (.int (0 : Int)))]))]) (.test 12 24)),
    (.openRegion .block 13),
    (.eval (.call 2 [(.lend (.Owner (0, [.Fst]))), (.lend (.Owner (1, [])))]) (.store (.Owner (0, [.Fst])) 14)),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.int (2 : Int)))]) (.test 15 18)),
    (.openRegion .block 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (0, [.Snd])) 17))] ++
    [
    (.fallTo 21),
    (.openRegion .block 19),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst])))]) (.store (.Owner (0, [.Snd])) 20)),
    (.fallTo 21),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 22)),
    (.fallTo 23),
    .continueLoop,
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFlow.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off off), off] [],
    row 6 [(.record off off), off] [((.lOpen .block), [])],
    row 7 [(.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 11 [(.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [(.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 24 [(.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 25 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 15 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 18 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 19 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 20 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 21 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 23 [(.record onBit onBit), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 26 [off, off] []],
    [
    row 27 [off, onBit] []],
    [
    row 28 [onBit, onBit] []],
    [
    row 29 [off] []]] := by rfl

theorem request_eq : request OgFlow.ifc OgFlow.own OgFlow.ph OgFlow.main_rows
    OgFlow.start OgFlow.result OgFlow.after := rfl

theorem verdict_type : validate11 OgFlow.g OgFlow.ifc OgFlow.own OgFlow.ph
    OgFlow.evidence 0 OgFlow.start OgFlow.main_rows OgFlow.result OgFlow.after = true :=
  OgFlow.verdict

end Core0.OgFlow.Contracts

namespace Core0.OgForEach.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForEach.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, (.record intT intT), unitT, unitT, (.record intT intT), (.record intT intT)]), 4),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 40),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 45),
    ((OgSpec.descriptor [] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 47),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 49)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 5 6),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 7)),
    (.declare 6 8),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 9)),
    (.declare 1 10),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 11)),
    (.declare 2 12),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [.Fst])) 13)),
    (.eval (.call 4 []) (.store (.Owner (2, [.Snd])) 14)),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeMove (2, []))]) (.ignore 15)),
    (.perform (.watch 5 (1, []) []) 16),
    (.openRegion (.iter 16 16) 17)] ++
    [
    (.perform (.touch 5) 18),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 19 36)),
    (.openRegion .block 20),
    (.perform (.watch 6 (1, []) []) 21),
    (.openRegion (.iter 21 21) 22),
    (.perform (.touch 6) 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 24 32)),
    (.openRegion .block 25),
    (.eval (.call 7 [(.lend (.Owner (6, [.Fst]))), (.lend (.Via 0 []))]) (.test 26 30)),
    (.openRegion .block 27),
    (.perform (.last 5) 28),
    (.perform (.last 6) 29),
    (.eval (.atom (.copyInt (.Owner (5, [.Fst])))) .give),
    (.fallTo 31),
    .continueLoop,
    (.perform (.last 6) 33),
    (.fallTo 34)] ++
    [
    (.fallTo 35),
    .continueLoop,
    (.perform (.last 5) 37),
    (.fallTo 38),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 39)),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 43)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 44)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForEach.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off, off, (.record off off), hole, hole, (.record off off), (.record off off)] [],
    row 5 [off, off, (.record off off), hole, hole, (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 6 [off, off, (.record off off), hole, hole, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5)])],
    row 7 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 5)])],
    row 8 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 9 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 10 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 11 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 12 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 13 [off, onBit, (.record onBit off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]] ++
    [
    row 14 [off, onBit, (.record onBit onBit), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 15 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 16 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 17 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 18 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 19 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 36 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 20 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 37 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 21 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])] ++
    [
    row 38 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 22 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 39 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 23 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 24 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 32 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 25 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 33 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 26 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 30 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])] ++
    [
    row 34 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 27 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 31 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 35 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 28 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(6, (.loan (.loc (1, []))))], [(6, [])]), []),
    row 29 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]],
    [
    row 40 [off] [],
    row 41 [off] [((.lOpen .block), [])],
    row 42 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 44 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 45 [off] []],
    [
    row 46 [] []],
    [
    row 47 [off, (.record onBit onBit)] []],
    [
    row 48 [off] []],
    [
    row 49 [off, off] []]] := by rfl

theorem request_eq : request OgForEach.ifc OgForEach.own OgForEach.ph OgForEach.main_rows
    OgForEach.start OgForEach.result OgForEach.after := rfl

theorem verdict_type : validate11 OgForEach.g OgForEach.ifc OgForEach.own OgForEach.ph
    OgForEach.evidence 0 OgForEach.start OgForEach.main_rows OgForEach.result OgForEach.after = true :=
  OgForEach.verdict

end Core0.OgForEach.Contracts

namespace Core0.OgForEachMut.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForEachMut.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, (.record intT intT), unitT, unitT, (.record intT intT), (.record intT intT)]), 4),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 39),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 44),
    ((OgSpec.descriptor [] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 48)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 5 6),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 7)),
    (.declare 6 8),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 9)),
    (.declare 1 10),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 11)),
    (.declare 2 12),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [.Fst])) 13)),
    (.eval (.call 4 []) (.store (.Owner (2, [.Snd])) 14)),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeMove (2, []))]) (.ignore 15)),
    (.perform (.watch 5 (1, []) []) 16),
    (.openRegion (.iter 16 16) 17)] ++
    [
    (.perform (.touch 5) 18),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 19 35)),
    (.openRegion .block 20),
    (.perform (.watch 6 (1, []) []) 21),
    (.openRegion (.iter 21 21) 22),
    (.perform (.touch 6) 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 24 31)),
    (.openRegion .block 25),
    (.eval (.call 7 [(.lend (.Owner (6, [.Fst]))), (.lend (.Via 0 []))]) (.test 26 29)),
    (.openRegion .block 27),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 28)),
    (.fallTo 29),
    (.fallTo 30),
    .continueLoop,
    (.perform (.last 6) 32),
    (.fallTo 33),
    (.fallTo 34)] ++
    [
    .continueLoop,
    (.perform (.last 5) 36),
    (.fallTo 37),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 38)),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 40),
    (.declare 0 41),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 42)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 43)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForEachMut.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off, off, (.record off off), hole, hole, (.record off off), (.record off off)] [],
    row 5 [off, off, (.record off off), hole, hole, (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 6 [off, off, (.record off off), hole, hole, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 5)])],
    row 7 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 5)])],
    row 8 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 9 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])],
    row 10 [off, off, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 11 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 12 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 13 [off, onBit, (.record onBit off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]] ++
    [
    row 14 [off, onBit, (.record onBit onBit), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 15 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 16 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 17 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 18 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 19 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 35 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 20 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 36 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 21 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])] ++
    [
    row 37 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 22 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 38 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])],
    row 23 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 24 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 31 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 25 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 32 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 26 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 29 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])] ++
    [
    row 33 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 27 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 30 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []),
    row 34 [off, onBit, (.record off off), hole, hole, (.record onBit onBit), (.record onBit onBit)] [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])],
    [
    row 39 [off] [],
    row 40 [off] [((.lOpen .block), [])],
    row 41 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 42 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 44 [off] []],
    [
    row 45 [] []],
    [
    row 46 [off, (.record onBit onBit)] []],
    [
    row 47 [off] []],
    [
    row 48 [off, off] []]] := by rfl

theorem request_eq : request OgForEachMut.ifc OgForEachMut.own OgForEachMut.ph OgForEachMut.main_rows
    OgForEachMut.start OgForEachMut.result OgForEachMut.after := rfl

theorem verdict_type : validate11 OgForEachMut.g OgForEachMut.ifc OgForEachMut.own OgForEachMut.ph
    OgForEachMut.evidence 0 OgForEachMut.start OgForEachMut.main_rows OgForEachMut.result OgForEachMut.after = false :=
  OgForEachMut.verdict

end Core0.OgForEachMut.Contracts

namespace Core0.OgForEachShared.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForEachShared.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, (.record intT intT)]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), intT, unitT, (.record intT intT)]), 14),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 39),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 40),
    ((OgSpec.descriptor [] (.owned intT) []), 41),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 42),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 43)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 4 [(.lend (.Owner (3, [.Fst]))), (.takeExpr (.call 3 [(.takeExpr (.call 2 [(.lend (.Owner (3, [.Snd])))]))]))]))]) (.store (.Owner (1, [])) 10)),
    (.fallTo 11),
    .continueLoop,
    (.fallTo 13),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 15),
    (.declare 4 16),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 17))] ++
    [
    (.declare 0 18),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 19)),
    (.declare 1 20),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Fst])) 21)),
    (.eval (.call 5 []) (.store (.Owner (1, [.Snd])) 22)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 23)),
    (.declare 2 24),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 25)),
    (.perform (.watch 4 (0, []) []) 26),
    (.openRegion (.iter 26 26) 27),
    (.perform (.touch 4) 28),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 29 33)),
    (.openRegion .block 30),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (2, [])) 31)),
    (.fallTo 32),
    .continueLoop,
    (.perform (.last 4) 34)] ++
    [
    (.fallTo 35),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 36),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 37)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForEachShared.evidence = [
    [
    row 1 [off, off, hole, (.record off off)] [],
    row 2 [off, off, hole, (.record off off)] [((.lOpen .block), [])],
    row 3 [off, off, hole, (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 13 [off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 10 [off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 14 [off, (.record off off), off, hole, (.record off off)] [],
    row 15 [off, (.record off off), off, hole, (.record off off)] [((.lOpen .block), [])],
    row 16 [off, (.record off off), off, hole, (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 17 [off, (.record off off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)])],
    row 18 [off, (.record off off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 19 [onBit, (.record off off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 20 [onBit, (.record off off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 21 [onBit, (.record onBit off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 22 [onBit, (.record onBit onBit), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 23 [onBit, (.record off off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]] ++
    [
    row 24 [onBit, (.record off off), off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 25 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 26 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 27 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 28 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 29 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 33 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 30 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 34 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 31 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])] ++
    [
    row 35 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 32 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 36 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 37 [onBit, (.record off off), onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]],
    [
    row 38 [off] []],
    [
    row 39 [onBit] []],
    [
    row 40 [off, onBit] []],
    [
    row 41 [] []],
    [
    row 42 [off, (.record onBit onBit)] []],
    [
    row 43 [off, off] []]] := by rfl

theorem request_eq : request OgForEachShared.ifc OgForEachShared.own OgForEachShared.ph OgForEachShared.main_rows
    OgForEachShared.start OgForEachShared.result OgForEachShared.after := rfl

theorem verdict_type : validate11 OgForEachShared.g OgForEachShared.ifc OgForEachShared.own OgForEachShared.ph
    OgForEachShared.evidence 0 OgForEachShared.start OgForEachShared.main_rows OgForEachShared.result OgForEachShared.after = true :=
  OgForEachShared.verdict

end Core0.OgForEachShared.Contracts
