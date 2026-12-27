import Pilot.BackfillOgIsChainCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgIsChain.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgIsChain.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [(.record intT (.record intT (.record intT unitT))), intT, unitT, intT, intT]), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 50),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 55),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT unitT))))] (.owned intT) []), 56),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 57)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (3 : Int)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (1, [.Snd, .Fst])) 9)),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 10 19)),
    (.openRegion .block 11),
    (.declare 2 12),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd, .Fst])))) (.store (.Owner (2, [])) 13)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.test 14 18)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 15 18)),
    (.openRegion .block 16),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give)] ++
    [
    (.fallTo 34),
    (.fallTo 19),
    (.openRegion .block 20),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 21 32)),
    (.openRegion .block 22),
    (.perform (.watch 6 (1, [.Snd, .Snd, .Fst]) []) 23),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.test 24 30)),
    (.openRegion .block 25),
    (.perform (.touch 6) 26),
    (.perform (.last 6) 27),
    (.fallTo 28),
    (.perform (.last 6) 29),
    (.fallTo 32),
    (.perform (.last 6) 31),
    (.fallTo 32),
    (.perform (.last 6) 33),
    (.fallTo 34)] ++
    [
    (.perform (.last 6) 35),
    (.declare 4 36),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 37)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 38 48)),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 39 48)),
    (.openRegion .block 40),
    (.declare 5 41),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd, .Fst])))) (.store (.Owner (5, [])) 42)),
    (.eval (.call 5 [(.lend (.Owner (5, []))), (.lend (.Via 0 []))]) (.test 43 47)),
    (.openRegion .block 44),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (4, [])) 45)),
    (.fallTo 46),
    (.fallTo 48),
    (.fallTo 48),
    (.perform (.last 6) 49),
    (.eval (.atom (.copyInt (.Owner (4, [])))) .give),
    (.openRegion .block 51)] ++
    [
    (.declare 0 52),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (0, [])) 53)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 54)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgIsChain.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, (.record off (.record off (.record off hole))), off, hole, off, off] [],
    row 6 [off, (.record off (.record off (.record off hole))), off, hole, off, off] [((.lOpen .block), [])],
    row 7 [off, (.record off (.record off (.record off hole))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 19 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 11 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 20 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 12 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 21 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 32 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 13 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), onBit, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 22 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 33 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 14 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), onBit, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), onBit, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 23 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), []),
    row 34 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 15 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), onBit, hole, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 24 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), []),
    row 30 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), []),
    row 35 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 16 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), onBit, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 25 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), []),
    row 31 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 36 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 26 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst]))))], [(6, [])]), []),
    row 37 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 27 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 38 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 48 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 28 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 39 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 49 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 29 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 40 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 41 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 42 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 43 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]] ++
    [
    row 47 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 44 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 45 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 46 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), off, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])]],
    [
    row 50 [off] [],
    row 51 [off] [((.lOpen .block), [])],
    row 52 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 53 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 54 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 55 [off, onBit] []],
    [
    row 56 [(.record off (.record off (.record off hole)))] []],
    [
    row 57 [off, off] []]] := by rfl

theorem request_eq : request OgIsChain.ifc OgIsChain.own OgIsChain.ph OgIsChain.main_rows
    OgIsChain.start OgIsChain.result OgIsChain.after := rfl

theorem verdict_type : validate11 OgIsChain.g OgIsChain.ifc OgIsChain.own OgIsChain.ph
    OgIsChain.evidence 0 OgIsChain.start OgIsChain.main_rows OgIsChain.result OgIsChain.after = true :=
  OgIsChain.verdict

end Core0.OgIsChain.Contracts

namespace Core0.OgIsChainBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgIsChainBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT unitT)))] (.owned intT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT unitT)), unitT]), 4),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 24)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (0, [])) 7)),
    (.eval (.call 2 []) (.store (.Owner (0, [.Snd, .Fst])) 8)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 9 20)),
    (.openRegion .block 10),
    (.perform (.watch 2 (0, [.Snd, .Fst]) []) 11),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.test 12 18)),
    (.openRegion .block 13),
    (.perform (.touch 2) 14),
    (.perform (.last 2) 15),
    (.fallTo 16),
    (.perform (.last 2) 17)] ++
    [
    (.fallTo 20),
    (.perform (.last 2) 19),
    (.fallTo 20),
    (.perform (.last 2) 21),
    (.perform (.last 2) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgIsChainBad.evidence = [
    [
    row 1 [(.record off (.record off hole))] [],
    row 2 [(.record off (.record off hole))] [((.lOpen .block), [])],
    row 3 [(.record off (.record off hole))] [((.lOpen .block), [])]],
    [
    row 4 [(.record off (.record off hole)), hole] [],
    row 5 [(.record off (.record off hole)), hole] [((.lOpen .block), [])],
    row 6 [(.record off (.record off hole)), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Fst]))))], [(2, [])]), [])] ++
    [
    row 22 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 23 [] []],
    [
    row 24 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgIsChainBad.ifc OgIsChainBad.own OgIsChainBad.ph OgIsChainBad.main_rows
    OgIsChainBad.start OgIsChainBad.result OgIsChainBad.after := rfl

theorem verdict_type : validate11 OgIsChainBad.g OgIsChainBad.ifc OgIsChainBad.own OgIsChainBad.ph
    OgIsChainBad.evidence 0 OgIsChainBad.start OgIsChainBad.main_rows OgIsChainBad.result OgIsChainBad.after = false :=
  OgIsChainBad.verdict

end Core0.OgIsChainBad.Contracts

namespace Core0.OgLiteralTemp.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgLiteralTemp.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT), (.byBorrow, (.record intT (.record unitT (.record unitT intT))))] (.owned unitT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, (.record intT intT))] (.owned unitT) [intT, intT]), 13),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record unitT (.record unitT intT))), intT, (.record intT (.record unitT (.record unitT intT))), (.record intT intT)]), 21),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record unitT intT))))] (.owned intT) []), 42),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 43),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 44),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 45),
    ((OgSpec.descriptor [] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 47)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (3, [])) 4)),
    (.eval (.call 3 [(.lend (.Via 2 []))]) (.test 5 8)),
    (.openRegion .block 6),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 7)),
    (.fallTo 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 10)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 11)),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeMove (4, []))]) (.ignore 12)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.call 6 [(.lend (.Via 1 [.Fst])), (.lend (.Via 1 [.Snd]))]) (.store (.Owner (2, [])) 16)),
    (.declare 3 17)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 18)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 19)),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeMove (3, []))]) (.ignore 20)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22),
    (.declare 0 23),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 24)),
    (.declare 1 25),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 26)),
    (.declare 2 27),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.unit ()) (.int (0 : Int))))))) (.store (.Owner (2, [])) 28)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 29)),
    (.declare 3 30),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (3, [])) 31)),
    (.declare 4 32),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.unit ()) (.record (.unit ()) (.int (5 : Int))))))) (.store (.Owner (4, [])) 33)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 34))] ++
    [
    (.declare 5 35),
    (.eval (.atom (.lit (.record (.int (3 : Int)) (.int (4 : Int))))) (.store (.Owner (5, [])) 36)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 37)),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.ignore 38)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 39),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 40),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 41),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgLiteralTemp.evidence = [
    [
    row 1 [off, off, (.record off (.record hole (.record hole off))), off, off] [],
    row 2 [off, off, (.record off (.record hole (.record hole off))), off, off] [((.lOpen .block), [])],
    row 3 [off, off, (.record off (.record hole (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, (.record off (.record hole (.record hole off))), onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, (.record off (.record hole (.record hole off))), onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [off, off, (.record off (.record hole (.record hole off))), onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 6 [off, off, (.record off (.record hole (.record hole off))), onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 9 [off, off, (.record off (.record hole (.record hole off))), onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 7 [off, off, (.record off (.record hole (.record hole off))), onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 10 [off, off, (.record off (.record hole (.record hole off))), onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]] ++
    [
    row 11 [off, off, (.record off (.record hole (.record hole off))), onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 12 [off, off, (.record off (.record hole (.record hole off))), onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 13 [off, (.record off off), off, off] [],
    row 14 [off, (.record off off), off, off] [((.lOpen .block), [])],
    row 15 [off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 16 [off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 17 [off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 18 [off, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 19 [off, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 20 [off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 21 [off, off, (.record off (.record hole (.record hole off))), off, (.record off (.record hole (.record hole off))), (.record off off)] [],
    row 22 [off, off, (.record off (.record hole (.record hole off))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [])],
    row 23 [off, off, (.record off (.record hole (.record hole off))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [onBit, off, (.record off (.record hole (.record hole off))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [onBit, off, (.record off (.record hole (.record hole off))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, onBit, (.record off (.record hole (.record hole off))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 27 [onBit, onBit, (.record off (.record hole (.record hole off))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 28 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 29 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), off, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 31 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 32 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record off (.record hole (.record hole off))), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 41 [onBit, onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), onBit, (.record onBit (.record (.unit true) (.record (.unit true) onBit))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 42 [(.record off (.record hole (.record hole off)))] []],
    [
    row 43 [off, onBit] []],
    [
    row 44 [off, onBit] []],
    [
    row 45 [off, off] []],
    [
    row 46 [] []],
    [
    row 47 [off] []]] := by rfl

theorem request_eq : request OgLiteralTemp.ifc OgLiteralTemp.own OgLiteralTemp.ph OgLiteralTemp.main_rows
    OgLiteralTemp.start OgLiteralTemp.result OgLiteralTemp.after := rfl

theorem verdict_type : validate11 OgLiteralTemp.g OgLiteralTemp.ifc OgLiteralTemp.own OgLiteralTemp.ph
    OgLiteralTemp.evidence 0 OgLiteralTemp.start OgLiteralTemp.main_rows OgLiteralTemp.result OgLiteralTemp.after = true :=
  OgLiteralTemp.verdict

end Core0.OgLiteralTemp.Contracts

namespace Core0.OgLiteralTempBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgLiteralTempBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, (.record intT (.record unitT unitT)))] (.owned unitT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, (.record intT (.record unitT unitT))]), 7),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT unitT)))] (.owned intT) []), 19),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 20),
    ((OgSpec.descriptor [] (.owned intT) []), 21)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 1 []))]) (.test 3 6)),
    (.openRegion .block 4),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.ignore 5)),
    (.fallTo 6),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 10)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0 : Int)))]) (.ignore 11)),
    (.perform (.watch 2 (0, []) []) 12),
    (.declare 2 13),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.unit ()))))) (.store (.Owner (2, [])) 14)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 15)),
    (.perform (.touch 2) 16),
    (.perform (.last 2) 17)] ++
    [
    (.perform (.last 2) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgLiteralTempBad.evidence = [
    [
    row 1 [off, (.record off (.record hole hole))] [],
    row 2 [off, (.record off (.record hole hole))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record hole hole))] [((.lOpen .block), [])],
    row 6 [off, (.record off (.record hole hole))] [((.lOpen .block), [])],
    row 4 [off, (.record off (.record hole hole))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 5 [off, (.record off (.record hole hole))] [((.lOpen .block), []), ((.lOpen .block), [])]],
    [
    row 7 [off, hole, (.record off (.record hole hole))] [],
    row 8 [off, hole, (.record off (.record hole hole))] [((.lOpen .block), [])],
    row 9 [off, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 13 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 14 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 19 [(.record off (.record hole hole))] []],
    [
    row 20 [off, onBit] []],
    [
    row 21 [] []]] := by rfl

theorem request_eq : request OgLiteralTempBad.ifc OgLiteralTempBad.own OgLiteralTempBad.ph OgLiteralTempBad.main_rows
    OgLiteralTempBad.start OgLiteralTempBad.result OgLiteralTempBad.after := rfl

theorem verdict_type : validate11 OgLiteralTempBad.g OgLiteralTempBad.ifc OgLiteralTempBad.own OgLiteralTempBad.ph
    OgLiteralTempBad.evidence 0 OgLiteralTempBad.start OgLiteralTempBad.main_rows OgLiteralTempBad.result OgLiteralTempBad.after = false :=
  OgLiteralTempBad.verdict

end Core0.OgLiteralTempBad.Contracts

namespace Core0.OgLogic.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgLogic.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 8),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 30),
    ((OgSpec.descriptor [] (.owned intT) []), 31)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.ignore 7)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 11)),
    (.declare 0 12),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 3 15),
    (.perform (.touch 1) 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.perform (.last 1) 18),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 19 22)),
    (.openRegion .block 20),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 21)),
    (.fallTo 22),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 23 25)),
    (.openRegion .block 24),
    (.fallTo 25),
    (.perform (.last 1) 26),
    (.perform (.last 1) 27),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgLogic.evidence = [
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
    row 8 [off, hole, off, off] [],
    row 9 [off, hole, off, off] [((.lOpen .block), [])],
    row 10 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 11 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 12 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 13 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 14 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 18 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 19 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 22 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 20 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 23 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 25 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 21 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 24 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 26 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 27 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]],
    [
    row 28 [off] []],
    [
    row 29 [onBit, onBit] []],
    [
    row 30 [off] []],
    [
    row 31 [] []]] := by rfl

theorem request_eq : request OgLogic.ifc OgLogic.own OgLogic.ph OgLogic.main_rows
    OgLogic.start OgLogic.result OgLogic.after := rfl

theorem verdict_type : validate11 OgLogic.g OgLogic.ifc OgLogic.own OgLogic.ph
    OgLogic.evidence 0 OgLogic.start OgLogic.main_rows OgLogic.result OgLogic.after = true :=
  OgLogic.verdict

end Core0.OgLogic.Contracts

namespace Core0.OgLogicBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgLogicBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 8),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 31),
    ((OgSpec.descriptor [] (.owned intT) []), 32)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.ignore 7)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 11)),
    (.declare 0 12),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 3 15),
    (.perform (.touch 1) 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 18 21)),
    (.openRegion .block 19),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 20)),
    (.fallTo 21),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 22 26)),
    (.openRegion .block 23),
    (.perform (.touch 1) 24),
    (.perform (.last 1) 25),
    (.fallTo 26),
    (.perform (.last 1) 27),
    (.perform (.last 1) 28),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgLogicBad.evidence = [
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
    row 8 [off, hole, off, off] [],
    row 9 [off, hole, off, off] [((.lOpen .block), [])],
    row 10 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 11 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 12 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 13 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 14 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 18 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 21 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 19 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 22 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 26 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 23 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 27 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 24 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 28 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])],
    row 25 [onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]] ++
    [
    row 26 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])]],
    [
    row 29 [off] []],
    [
    row 30 [onBit, onBit] []],
    [
    row 31 [off] []],
    [
    row 32 [] []]] := by rfl

theorem request_eq : request OgLogicBad.ifc OgLogicBad.own OgLogicBad.ph OgLogicBad.main_rows
    OgLogicBad.start OgLogicBad.result OgLogicBad.after := rfl

theorem verdict_type : validate11 OgLogicBad.g OgLogicBad.ifc OgLogicBad.own OgLogicBad.ph
    OgLogicBad.evidence 0 OgLogicBad.start OgLogicBad.main_rows OgLogicBad.result OgLogicBad.after = false :=
  OgLogicBad.verdict

end Core0.OgLogicBad.Contracts

namespace Core0.OgLogicCalls.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgLogicCalls.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT]), 9),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT]), 19),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 55),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 56),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 57)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (3 : Int)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (2 : Int)))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 1 11),
    (.declare 2 12),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 13)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 14 17)),
    (.openRegion .block 15),
    (.eval (.call 1 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 16)),
    (.fallTo 17)] ++
    [
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (1, [])) 18)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [])) 22)),
    (.declare 1 23),
    (.declare 3 24),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 25)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 29 26)),
    (.openRegion .block 27),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 28)),
    (.fallTo 29),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (1, [])) 30)),
    (.declare 2 31),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 32)),
    (.declare 4 33),
    (.declare 5 34)] ++
    [
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 35)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.test 36 39)),
    (.openRegion .block 37),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 38)),
    (.fallTo 39),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (4, [])) 40)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 44 41)),
    (.openRegion .block 42),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (4, [])) 43)),
    (.fallTo 44),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 45 48)),
    (.openRegion .block 46),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 47)),
    (.fallTo 48),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 49 52)),
    (.openRegion .block 50),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [])) 51))] ++
    [
    (.fallTo 52),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 53),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 54)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgLogicCalls.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, off] [],
    row 6 [off, off] [((.lOpen .block), [])],
    row 7 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 9 [off, off, off] [],
    row 10 [off, off, off] [((.lOpen .block), [])],
    row 11 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 12 [off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 13 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 14 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 17 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 15 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 18 [off, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 16 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 19 [off, off, off, off, off, off] [],
    row 20 [off, off, off, off, off, off] [((.lOpen .block), [])],
    row 21 [off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 24 [onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 29 [onBit, off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [onBit, onBit, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 27 [onBit, off, off, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 31 [onBit, onBit, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 28 [onBit, off, off, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 32 [onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, onBit, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [onBit, onBit, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, onBit, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [onBit, onBit, onBit, onBit, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 40 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, onBit, onBit, onBit, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 43 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 55 [off, onBit] []],
    [
    row 56 [onBit, onBit] []],
    [
    row 57 [off] []]] := by rfl

theorem request_eq : request OgLogicCalls.ifc OgLogicCalls.own OgLogicCalls.ph OgLogicCalls.main_rows
    OgLogicCalls.start OgLogicCalls.result OgLogicCalls.after := rfl

theorem verdict_type : validate11 OgLogicCalls.g OgLogicCalls.ifc OgLogicCalls.own OgLogicCalls.ph
    OgLogicCalls.evidence 0 OgLogicCalls.start OgLogicCalls.main_rows OgLogicCalls.result OgLogicCalls.after = true :=
  OgLogicCalls.verdict

end Core0.OgLogicCalls.Contracts

namespace Core0.OgLoopBreak.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgLoopBreak.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT, intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 23),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 26)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.declare 1 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 9)),
    (.openRegion (.iter 9 9) 10),
    (.openRegion .block 11),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 12)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2 : Int)))]) (.test 13 16)),
    (.openRegion .block 14),
    (.perform (.watch 2 (0, []) []) 15),
    (.eval (.atom (.lit (.unit ()))) .leave),
    (.fallTo 17)] ++
    [
    .continueLoop,
    (.perform (.touch 2) 19),
    (.perform (.last 2) 20),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.perform (.last 2) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, some ((.Owner (4, [])), 18), none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgLoopBreak.evidence = [
    [
    row 1 [off, off, hole, off, hole] [],
    row 2 [off, off, hole, off, hole] [((.lOpen .block), [])],
    row 3 [off, off, hole, off, hole] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, off, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, off, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 8 [onBit, off, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 9 [onBit, onBit, hole, onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 10 [onBit, onBit, hole, onBit, hole] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 11 [onBit, onBit, hole, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 12 [onBit, onBit, hole, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 13 [onBit, onBit, hole, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 16 [onBit, onBit, hole, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 14 [onBit, onBit, hole, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 17 [onBit, onBit, hole, onBit, hole] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 15 [onBit, onBit, hole, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 18 [onBit, onBit, hole, onBit, (.unit true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 19 [onBit, onBit, hole, onBit, (.unit true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 20 [onBit, onBit, hole, onBit, (.unit true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 21 [onBit, onBit, hole, onBit, (.unit true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 22 [onBit, onBit, hole, onBit, (.unit true)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 23 [] []],
    [
    row 24 [off, onBit] []],
    [
    row 25 [off, onBit] []],
    [
    row 26 [off] []]] := by rfl

theorem request_eq : request OgLoopBreak.ifc OgLoopBreak.own OgLoopBreak.ph OgLoopBreak.main_rows
    OgLoopBreak.start OgLoopBreak.result OgLoopBreak.after := rfl

theorem verdict_type : validate11 OgLoopBreak.g OgLoopBreak.ifc OgLoopBreak.own OgLoopBreak.ph
    OgLoopBreak.evidence 0 OgLoopBreak.start OgLoopBreak.main_rows OgLoopBreak.result OgLoopBreak.after = true :=
  OgLoopBreak.verdict

end Core0.OgLoopBreak.Contracts
