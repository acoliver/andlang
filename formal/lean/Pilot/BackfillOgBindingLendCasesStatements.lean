import Pilot.BackfillOgBindingLendCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgBindingLend.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBindingLend.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT (.record intT unitT)) intT))] (.owned intT) [unitT, intT]), 5),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT (.record intT unitT)) intT), intT, unitT, intT, intT, unitT, unitT, intT]), 15),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 56),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 57),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 58),
    ((OgSpec.descriptor [] (.owned intT) []), 59),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 60),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 61)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst]))]) (.test 8 11)),
    (.openRegion .block 9),
    (.eval (.call 3 [(.lend (.Via 0 [.Fst, .Snd, .Fst]))]) (.store (.Owner (2, [])) 10)),
    (.fallTo 14),
    (.openRegion .block 12),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 13)),
    (.fallTo 14),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 0 17)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (0, [.Fst])) 18)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst, .Snd, .Fst])) 19)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 20)),
    (.declare 1 21),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 22)),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst])))]) (.test 23 34)),
    (.openRegion .block 24),
    (.perform (.watch 8 (0, [.Fst, .Snd, .Fst]) []) 25),
    (.declare 3 26),
    (.eval (.call 0 [(.lend (.Owner (0, [.Fst, .Snd, .Fst])))]) (.store (.Owner (3, [])) 27)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 28)),
    (.declare 4 29),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst, .Snd, .Fst])))]) (.store (.Owner (4, [])) 30)),
    (.perform (.last 8) 31),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 32),
    (.perform (.last 8) 33),
    (.fallTo 36)] ++
    [
    (.openRegion .block 35),
    (.fallTo 36),
    (.perform (.last 8) 37),
    (.perform (.watch 9 (0, [.Fst]) []) 38),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst])))]) (.test 39 45)),
    (.openRegion .block 40),
    (.perform (.watch 10 (0, [.Fst, .Snd, .Fst]) []) 41),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeExpr (.call 0 [(.lend (.Owner (0, [.Fst, .Snd, .Fst])))]))]) (.store (.Owner (1, [])) 42)),
    (.perform (.last 10) 43),
    (.perform (.last 10) 44),
    (.fallTo 45),
    (.perform (.last 9) 46),
    (.perform (.last 10) 47),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (0, [.Snd])) 48)),
    (.declare 7 49),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (7, [])) 50)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 51)] ++
    [
    (.perform (.inspect (.copyInt (.Owner (7, [])))) 52),
    (.perform (.last 8) 53),
    (.perform (.last 9) 54),
    (.perform (.last 10) 55),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBindingLend.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record (.record off (.record off hole)) off), hole, off] [],
    row 6 [(.record (.record off (.record off hole)) off), hole, off] [((.lOpen .block), [])],
    row 7 [(.record (.record off (.record off hole)) off), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [(.record (.record off (.record off hole)) off), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 11 [(.record (.record off (.record off hole)) off), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [(.record (.record off (.record off hole)) off), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 12 [(.record (.record off (.record off hole)) off), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record (.record off (.record off hole)) off), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 13 [(.record (.record off (.record off hole)) off), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 14 [(.record (.record off (.record off hole)) off), hole, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 15 [(.record (.record off (.record off hole)) off), off, hole, off, off, hole, hole, off] [],
    row 16 [(.record (.record off (.record off hole)) off), off, hole, off, off, hole, hole, off] [((.lOpen .block), [])],
    row 17 [(.record (.record off (.record off hole)) off), off, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [(.record (.record onBit (.record onBit (.unit true))) off), off, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record (.record onBit (.record onBit (.unit true))) off), off, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record (.record onBit (.record onBit (.unit true))) onBit), off, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record (.record onBit (.record onBit (.unit true))) onBit), off, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 23 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 24 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 35 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 25 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), []),
    row 36 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), []),
    row 37 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 27 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, onBit, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), []),
    row 38 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), []),
    row 28 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, onBit, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), []),
    row 39 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), [])] ++
    [
    row 45 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), []),
    row 29 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, onBit, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), []),
    row 40 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), []),
    row 46 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 30 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, onBit, onBit, hole, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(8, [])]), []),
    row 41 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst])))), (10, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(10, []), (9, [])]), []),
    row 47 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, onBit, onBit, hole, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 42 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst])))), (10, (.loan (.loc (0, [.Fst, .Snd, .Fst]))))], [(10, []), (9, [])]), []),
    row 48 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 32 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, onBit, onBit, hole, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 43 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), []),
    row 49 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, onBit, onBit, hole, hole, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 44 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (0, [.Fst]))))], [(9, [])]), []),
    row 50 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 55 [(.record (.record onBit (.record onBit (.unit true))) onBit), onBit, hole, off, off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 56 [off] []],
    [
    row 57 [onBit] []],
    [
    row 58 [(.record off (.record off hole))] []],
    [
    row 59 [] []],
    [
    row 60 [off, off] []],
    [
    row 61 [off, onBit] []]] := by rfl

theorem request_eq : request OgBindingLend.ifc OgBindingLend.own OgBindingLend.ph OgBindingLend.main_rows
    OgBindingLend.start OgBindingLend.result OgBindingLend.after := rfl

theorem verdict_type : validate11 OgBindingLend.g OgBindingLend.ifc OgBindingLend.own OgBindingLend.ph
    OgBindingLend.evidence 0 OgBindingLend.start OgBindingLend.main_rows OgBindingLend.result OgBindingLend.after = true :=
  OgBindingLend.verdict

end Core0.OgBindingLend.Contracts

namespace Core0.OgBindingLendBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBindingLendBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record unitT intT)))] (.owned unitT) []), 5),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT intT)), unitT, intT]), 8),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 29)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Via 0 []) 7)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 9),
    (.declare 0 10),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (0, [])) 11)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd, .Snd])) 12)),
    (.eval (.call 6 [(.lend (.Owner (0, [])))]) (.test 13 23)),
    (.openRegion .block 14),
    (.perform (.watch 3 (0, [.Snd, .Snd]) []) 15),
    (.declare 2 16),
    (.eval (.call 0 [(.lend (.Owner (0, [.Snd, .Snd])))]) (.store (.Owner (2, [])) 17))] ++
    [
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 18)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 19),
    (.eval (.call 0 [(.lend (.Owner (0, [.Snd, .Snd])))]) (.ignore 20)),
    (.perform (.last 3) 21),
    (.perform (.last 3) 22),
    (.fallTo 23),
    (.perform (.last 3) 24),
    (.perform (.last 3) 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBindingLendBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off (.record hole off))] [],
    row 6 [(.record off (.record hole off))] [((.lOpen .block), [])],
    row 7 [(.record off (.record hole off))] [((.lOpen .block), [])]],
    [
    row 8 [(.record off (.record hole off)), hole, off] [],
    row 9 [(.record off (.record hole off)), hole, off] [((.lOpen .block), [])],
    row 10 [(.record off (.record hole off)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 24 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), [])] ++
    [
    row 25 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit (.record (.unit true) onBit)), hole, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), []),
    row 17 [(.record onBit (.record (.unit true) onBit)), hole, onBit] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), [])],
    [
    row 26 [off] []],
    [
    row 27 [onBit] []],
    [
    row 28 [] []],
    [
    row 29 [(.record off (.record hole off))] []]] := by rfl

theorem request_eq : request OgBindingLendBad.ifc OgBindingLendBad.own OgBindingLendBad.ph OgBindingLendBad.main_rows
    OgBindingLendBad.start OgBindingLendBad.result OgBindingLendBad.after := rfl

theorem verdict_type : validate11 OgBindingLendBad.g OgBindingLendBad.ifc OgBindingLendBad.own OgBindingLendBad.ph
    OgBindingLendBad.evidence 0 OgBindingLendBad.start OgBindingLendBad.main_rows OgBindingLendBad.result OgBindingLendBad.after = false :=
  OgBindingLendBad.verdict

end Core0.OgBindingLendBad.Contracts

namespace Core0.OgBindingLoopBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBindingLoopBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT intT)), unitT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 31),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 33)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 4)),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (0, [])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd])) 7)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 8 26)),
    (.openRegion .block 9),
    (.perform (.watch 4 (0, [.Snd, .Snd]) []) 10),
    (.perform (.watch 5 (0, [.Snd, .Snd]) []) 11),
    (.perform (.last 4) 12),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 6 (0, [.Snd, .Snd]) []) 14),
    (.openRegion (.iter 14 14) 15),
    (.perform (.touch 6) 16),
    (.eval (.call 3 [(.lend (.Owner (0, [.Snd, .Snd])))]) (.test 17 21))] ++
    [
    (.openRegion .block 18),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 19),
    (.fallTo 20),
    .continueLoop,
    (.perform (.last 6) 22),
    (.fallTo 23),
    (.perform (.last 5) 24),
    (.perform (.last 4) 25),
    (.fallTo 26),
    (.perform (.last 4) 27),
    (.perform (.last 5) 28),
    (.perform (.last 4) 29),
    (.perform (.last 5) 30),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBindingLoopBad.evidence = [
    [
    row 1 [(.record off (.record hole off)), hole, hole, hole, off] [],
    row 2 [(.record off (.record hole off)), hole, hole, hole, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole off)), hole, hole, hole, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [(.record off (.record hole off)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [(.record off (.record hole off)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 6 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 7 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 8 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 26 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 9 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]] ++
    [
    row 27 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 10 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Snd]))))], [(4, [])]), []),
    row 28 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 11 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd]))))], [(5, []), (4, [])]), []),
    row 29 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 12 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])] (([(5, (.loan (.loc (0, [.Snd, .Snd]))))], [(5, [])]), []),
    row 30 [(.record onBit (.record (.unit true) onBit)), hole, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]],
    [
    row 31 [] []],
    [
    row 32 [(.record off (.record hole off))] []],
    [
    row 33 [off] []]] := by rfl

theorem request_eq : request OgBindingLoopBad.ifc OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.main_rows
    OgBindingLoopBad.start OgBindingLoopBad.result OgBindingLoopBad.after := rfl

theorem verdict_type : validate11 OgBindingLoopBad.g OgBindingLoopBad.ifc OgBindingLoopBad.own OgBindingLoopBad.ph
    OgBindingLoopBad.evidence 0 OgBindingLoopBad.start OgBindingLoopBad.main_rows OgBindingLoopBad.result OgBindingLoopBad.after = false :=
  OgBindingLoopBad.verdict

end Core0.OgBindingLoopBad.Contracts

namespace Core0.OgBindingStoreBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBindingStoreBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT unitT)), unitT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 23),
    ((OgSpec.descriptor [] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 25)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (0, [])) 8)),
    (.eval (.call 4 []) (.store (.Owner (0, [.Snd, .Fst])) 9)),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 10 17)),
    (.openRegion .block 11),
    (.perform (.watch 2 (0, [.Snd, .Fst]) []) 12),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (0, [])) 13)),
    (.eval (.call 0 [(.lend (.Owner (0, [.Snd, .Fst])))]) (.ignore 14)),
    (.perform (.last 2) 15),
    (.perform (.last 2) 16),
    (.fallTo 19)] ++
    [
    (.openRegion .block 18),
    (.fallTo 19),
    (.perform (.last 2) 20),
    (.perform (.last 2) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBindingStoreBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off (.record off hole)), hole] [],
    row 6 [(.record off (.record off hole)), hole] [((.lOpen .block), [])],
    row 7 [(.record off (.record off hole)), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 18 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 12 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, [.Snd, .Fst]))))], [(2, [])]), [])] ++
    [
    row 19 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record onBit (.record onBit (.unit true))), hole] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 22 [off] []],
    [
    row 23 [onBit] []],
    [
    row 24 [] []],
    [
    row 25 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgBindingStoreBad.ifc OgBindingStoreBad.own OgBindingStoreBad.ph OgBindingStoreBad.main_rows
    OgBindingStoreBad.start OgBindingStoreBad.result OgBindingStoreBad.after := rfl

theorem verdict_type : validate11 OgBindingStoreBad.g OgBindingStoreBad.ifc OgBindingStoreBad.own OgBindingStoreBad.ph
    OgBindingStoreBad.evidence 0 OgBindingStoreBad.start OgBindingStoreBad.main_rows OgBindingStoreBad.result OgBindingStoreBad.after = false :=
  OgBindingStoreBad.verdict

end Core0.OgBindingStoreBad.Contracts

namespace Core0.OgBindingValue.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBindingValue.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT))), (.byBorrow, (.record intT (.record intT intT)))] (.owned intT) [intT, intT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) [unitT, intT]), 39),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT intT)), intT, unitT, intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), intT]), 53),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 91),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 92),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 93),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 94),
    ((OgSpec.descriptor [] (.owned intT) []), 95)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 6 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 21)),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (2, [])) 7)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 8 17)),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.copyInt (.Via 1 [.Snd, .Fst]))) (.store (.Owner (3, [])) 11)),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [])) 14)),
    (.fallTo 15),
    (.fallTo 20),
    (.fallTo 17)] ++
    [
    (.openRegion .block 18),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 19)),
    (.fallTo 20),
    (.fallTo 38),
    (.openRegion .block 22),
    (.declare 4 23),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd]))) (.store (.Owner (4, [])) 24)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 25 34)),
    (.openRegion .block 26),
    (.declare 5 27),
    (.eval (.atom (.copyInt (.Via 1 [.Snd, .Snd]))) (.store (.Owner (5, [])) 28)),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.test 29 33)),
    (.openRegion .block 30),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [])) 31)),
    (.fallTo 32),
    (.fallTo 37),
    (.fallTo 34)] ++
    [
    (.openRegion .block 35),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 36)),
    (.fallTo 37),
    (.fallTo 38),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 40),
    (.declare 2 41),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 42 49)),
    (.openRegion .block 43),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Fst]))])), (.takeLiteral (.int (0 : Int)))]) (.test 44 48)),
    (.openRegion .block 45),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 46)),
    (.fallTo 47),
    (.fallTo 52),
    (.fallTo 49),
    (.openRegion .block 50),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 51))] ++
    [
    (.fallTo 52),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (0, [])) 56)),
    (.eval (.call 7 []) (.store (.Owner (0, [.Snd, .Fst])) 57)),
    (.declare 1 58),
    (.declare 4 59),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (1 : Int)) (.int (0 : Int)))))) (.store (.Owner (4, [])) 60)),
    (.declare 5 61),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (1 : Int)) (.int (0 : Int)))))) (.store (.Owner (5, [])) 62)),
    (.eval (.call 0 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (1, [])) 63)),
    (.declare 6 64),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (6, [])) 65)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.test 66 69)),
    (.openRegion .block 67),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (6, [])) 68))] ++
    [
    (.fallTo 69),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (1, [])) 70)),
    (.declare 3 71),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 72 83)),
    (.openRegion .block 73),
    (.perform (.watch 4 (0, [.Snd, .Fst]) []) 74),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (0, [.Snd, .Fst])))])), (.takeLiteral (.int (2 : Int)))]) (.test 75 81)),
    (.perform (.last 4) 76),
    (.openRegion .block 77),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 78)),
    (.fallTo 79),
    (.perform (.last 4) 80),
    (.fallTo 86),
    (.perform (.last 4) 82),
    (.fallTo 83),
    (.openRegion .block 84),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 85))] ++
    [
    (.fallTo 86),
    (.perform (.last 4) 87),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 88),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 89),
    (.perform (.last 4) 90),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBindingValue.evidence = [
    [
    row 1 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [],
    row 2 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 4 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 21 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 5 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 22 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])],
    row 6 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 23 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 7 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]] ++
    [
    row 24 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 8 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 17 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 25 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 34 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 9 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 18 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 26 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 35 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 10 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]] ++
    [
    row 19 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 27 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 36 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 11 [(.record off (.record off off)), (.record off (.record off off)), onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 20 [(.record off (.record off off)), (.record off (.record off off)), onBit, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 28 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 37 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 12 [(.record off (.record off off)), (.record off (.record off off)), onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 16 [(.record off (.record off off)), (.record off (.record off off)), onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 38 [(.record off (.record off off)), (.record off (.record off off)), off, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 6)])]] ++
    [
    row 29 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 33 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 13 [(.record off (.record off off)), (.record off (.record off off)), onBit, onBit, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 30 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 14 [(.record off (.record off off)), (.record off (.record off off)), onBit, onBit, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 31 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 15 [(.record off (.record off off)), (.record off (.record off off)), onBit, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])],
    row 32 [(.record off (.record off off)), (.record off (.record off off)), off, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6)])]],
    [
    row 39 [(.record off (.record off off)), hole, off] [],
    row 40 [(.record off (.record off off)), hole, off] [((.lOpen .block), [])],
    row 41 [(.record off (.record off off)), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 42 [(.record off (.record off off)), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 49 [(.record off (.record off off)), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 43 [(.record off (.record off off)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 50 [(.record off (.record off off)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 44 [(.record off (.record off off)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 48 [(.record off (.record off off)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 51 [(.record off (.record off off)), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 45 [(.record off (.record off off)), hole, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 52 [(.record off (.record off off)), hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 46 [(.record off (.record off off)), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 47 [(.record off (.record off off)), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 53 [(.record off (.record off off)), off, hole, off, (.record off (.record off off)), (.record off (.record off off)), off] [],
    row 54 [(.record off (.record off off)), off, hole, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [])],
    row 55 [(.record off (.record off off)), off, hole, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [(.record onBit (.record onBit onBit)), off, hole, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 57 [(.record onBit (.record onBit onBit)), off, hole, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 58 [(.record onBit (.record onBit onBit)), off, hole, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 59 [(.record onBit (.record onBit onBit)), off, hole, off, (.record off (.record off off)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [(.record onBit (.record onBit onBit)), off, hole, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [(.record onBit (.record onBit onBit)), off, hole, off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [(.record onBit (.record onBit onBit)), off, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 63 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 71 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 72 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 83 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 73 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 84 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 74 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (0, [.Snd, .Fst]))))], [(4, [])]), []),
    row 85 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (0, [.Snd, .Fst]))))], [(4, [])]), []),
    row 81 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (0, [.Snd, .Fst]))))], [(4, [])]), []),
    row 86 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 76 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 82 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 87 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 77 [(.record onBit (.record onBit onBit)), onBit, hole, off, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 88 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 78 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 89 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 79 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 90 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 80 [(.record onBit (.record onBit onBit)), onBit, hole, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 91 [(.record off (.record off off))] []],
    [
    row 92 [off, off] []],
    [
    row 93 [off] []],
    [
    row 94 [onBit, onBit] []],
    [
    row 95 [] []]] := by rfl

theorem request_eq : request OgBindingValue.ifc OgBindingValue.own OgBindingValue.ph OgBindingValue.main_rows
    OgBindingValue.start OgBindingValue.result OgBindingValue.after := rfl

theorem verdict_type : validate11 OgBindingValue.g OgBindingValue.ifc OgBindingValue.own OgBindingValue.ph
    OgBindingValue.evidence 0 OgBindingValue.start OgBindingValue.main_rows OgBindingValue.result OgBindingValue.after = true :=
  OgBindingValue.verdict

end Core0.OgBindingValue.Contracts

namespace Core0.OgBindingValueBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBindingValueBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT)))] (.owned intT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT intT)), unitT, intT]), 4),
    ((OgSpec.descriptor [] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 31),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 32)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (0, [])) 7)),
    (.eval (.call 2 []) (.store (.Owner (0, [.Snd, .Fst])) 8)),
    (.declare 2 9),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 10 22)),
    (.openRegion .block 11),
    (.perform (.watch 3 (0, [.Snd, .Fst]) []) 12),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.test 13 20)),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Owner (0, [.Snd, .Fst])))])), (.takeLiteral (.int (2 : Int)))]) (.test 14 20)),
    (.perform (.last 3) 15),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 17))] ++
    [
    (.fallTo 18),
    (.perform (.last 3) 19),
    (.fallTo 25),
    (.perform (.last 3) 21),
    (.fallTo 22),
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 24)),
    (.fallTo 25),
    (.perform (.last 3) 26),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 27),
    (.perform (.last 3) 28),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBindingValueBad.evidence = [
    [
    row 1 [(.record off (.record off off))] [],
    row 2 [(.record off (.record off off))] [((.lOpen .block), [])],
    row 3 [(.record off (.record off off))] [((.lOpen .block), [])]],
    [
    row 4 [(.record off (.record off off)), hole, off] [],
    row 5 [(.record off (.record off off)), hole, off] [((.lOpen .block), [])],
    row 6 [(.record off (.record off off)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 10 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 22 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 11 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 23 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]] ++
    [
    row 12 [(.record onBit (.record onBit onBit)), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Fst]))))], [(3, [])]), []),
    row 24 [(.record onBit (.record onBit onBit)), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 25 [(.record onBit (.record onBit onBit)), hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 26 [(.record onBit (.record onBit onBit)), hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 27 [(.record onBit (.record onBit onBit)), hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 28 [(.record onBit (.record onBit onBit)), hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]],
    [
    row 29 [] []],
    [
    row 30 [(.record off (.record off off))] []],
    [
    row 31 [off] []],
    [
    row 32 [onBit, onBit] []]] := by rfl

theorem request_eq : request OgBindingValueBad.ifc OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.main_rows
    OgBindingValueBad.start OgBindingValueBad.result OgBindingValueBad.after := rfl

theorem verdict_type : validate11 OgBindingValueBad.g OgBindingValueBad.ifc OgBindingValueBad.own OgBindingValueBad.ph
    OgBindingValueBad.evidence 0 OgBindingValueBad.start OgBindingValueBad.main_rows OgBindingValueBad.result OgBindingValueBad.after = false :=
  OgBindingValueBad.verdict

end Core0.OgBindingValueBad.Contracts

namespace Core0.OgBoxContents.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBoxContents.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT intT))))] (.owned intT) [intT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) [(.record intT intT)]), 15),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT (.record intT intT))), intT, intT, (.record intT intT), intT]), 22),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT intT))))] (.owned intT) []), 42),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 43),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 44),
    ((OgSpec.descriptor [] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record intT (.record intT intT))))] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 48)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 9)),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Fst]))])), (.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Snd]))]))]) (.store (.Owner (4, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 14),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 16),
    (.declare 2 17)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [.Fst])) 19)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd])) 20)),
    (.eval (.call 8 [(.takeMove (2, []))]) (.store (.Via 0 []) 21)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 23),
    (.declare 0 24),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (0, [])) 25)),
    (.eval (.call 9 [(.takeLiteral (.record (.int (0 : Int)) (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))))]) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 26)),
    (.eval (.call 9 [(.takeLiteral (.record (.int (0 : Int)) (.record (.int (2 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))))]) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 27)),
    (.declare 1 28),
    (.declare 3 29),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 30)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [.Fst])) 31)),
    (.eval (.call 7 []) (.store (.Owner (3, [.Snd])) 32)),
    (.eval (.call 8 [(.takeMove (3, []))]) (.store (.Owner (1, [])) 33)),
    (.declare 2 34)] ++
    [
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 35)),
    (.declare 4 36),
    (.eval (.call 10 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (4, [])) 37)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 38)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 39)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 40),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.ignore 41)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBoxContents.evidence = [
    [
    row 1 [(.record off (.record off (.record off off))), off, hole, hole, off] [],
    row 2 [(.record off (.record off (.record off off))), off, hole, hole, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off (.record off off))), off, hole, hole, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [(.record off (.record off (.record off off))), off, hole, hole, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 9 [(.record off (.record off (.record off off))), off, hole, hole, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [(.record off (.record off (.record off off))), off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 10 [(.record off (.record off (.record off off))), off, hole, hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 6 [(.record off (.record off (.record off off))), off, hole, hole, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 11 [(.record off (.record off (.record off off))), off, hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 7 [(.record off (.record off (.record off off))), onBit, hole, hole, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 12 [(.record off (.record off (.record off off))), off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 8 [(.record off (.record off (.record off off))), onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])]],
    [
    row 13 [(.record off off)] [],
    row 14 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 15 [off, off, (.record off off)] [],
    row 16 [off, off, (.record off off)] [((.lOpen .block), [])],
    row 17 [off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 18 [off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])],
    row 19 [off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])],
    row 20 [off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])],
    row 21 [off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 22 [(.record off (.record off (.record off off))), off, off, (.record off off), off] [],
    row 23 [(.record off (.record off (.record off off))), off, off, (.record off off), off] [((.lOpen .block), [])],
    row 24 [(.record off (.record off (.record off off))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 26 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 27 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 29 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 31 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 32 [(.record onBit (.record onBit (.record onBit onBit))), off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record onBit (.record onBit (.record onBit onBit))), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [(.record onBit (.record onBit (.record onBit onBit))), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [(.record onBit (.record onBit (.record onBit onBit))), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [(.record onBit (.record onBit (.record onBit onBit))), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [(.record onBit (.record onBit (.record onBit onBit))), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [(.record onBit (.record onBit (.record onBit onBit))), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [(.record onBit (.record onBit (.record onBit onBit))), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [(.record onBit (.record onBit (.record onBit onBit))), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [(.record onBit (.record onBit (.record onBit onBit))), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 42 [(.record off (.record off (.record off off)))] []],
    [
    row 43 [off] []],
    [
    row 44 [onBit, onBit] []],
    [
    row 45 [] []],
    [
    row 46 [(.record onBit onBit)] []],
    [
    row 47 [(.record onBit (.record onBit (.record onBit onBit)))] []],
    [
    row 48 [off, onBit] []]] := by rfl

theorem request_eq : request OgBoxContents.ifc OgBoxContents.own OgBoxContents.ph OgBoxContents.main_rows
    OgBoxContents.start OgBoxContents.result OgBoxContents.after := rfl

theorem verdict_type : validate11 OgBoxContents.g OgBoxContents.ifc OgBoxContents.own OgBoxContents.ph
    OgBoxContents.evidence 0 OgBoxContents.start OgBoxContents.main_rows OgBoxContents.result OgBoxContents.after = true :=
  OgBoxContents.verdict

end Core0.OgBoxContents.Contracts

namespace Core0.OgBoxContentsBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBoxContentsBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, unitT, intT, (.record intT intT)]), 3),
    ((OgSpec.descriptor [] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 31),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 32),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 35)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 4),
    (.declare 4 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 6)),
    (.declare 0 7),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 8)),
    (.declare 1 9),
    (.declare 5 10),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 11)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [.Fst])) 12)),
    (.eval (.call 2 []) (.store (.Owner (5, [.Snd])) 13)),
    (.eval (.call 3 [(.takeMove (5, []))]) (.store (.Owner (1, [])) 14)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 15)),
    (.declare 2 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 17))] ++
    [
    (.perform (.watch 4 (0, []) []) 18),
    (.openRegion (.iter 18 18) 19),
    (.perform (.touch 4) 20),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 21 26)),
    (.openRegion .block 22),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 5 [(.lend (.Owner (4, [])))]))]) (.store (.Owner (2, [])) 23)),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.ignore 24)),
    (.fallTo 25),
    .continueLoop,
    (.perform (.last 4) 27),
    (.fallTo 28),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 29),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBoxContentsBad.evidence = [
    [
    row 1 [(.record off off)] [],
    row 2 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 3 [off, off, off, hole, off, (.record off off)] [],
    row 4 [off, off, off, hole, off, (.record off off)] [((.lOpen .block), [])],
    row 5 [off, off, off, hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 6 [off, off, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 7 [off, off, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 8 [onBit, off, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 9 [onBit, off, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 10 [onBit, off, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 11 [onBit, off, off, hole, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 12 [onBit, off, off, hole, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]] ++
    [
    row 13 [onBit, off, off, hole, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 14 [onBit, onBit, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 15 [onBit, off, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 16 [onBit, off, off, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 17 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 18 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 19 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 20 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 21 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 26 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])] ++
    [
    row 22 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 27 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 23 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 18 18)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 28 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 29 [onBit, off, onBit, hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]],
    [
    row 30 [] []],
    [
    row 31 [(.record onBit onBit)] []],
    [
    row 32 [off, onBit] []],
    [
    row 33 [off] []],
    [
    row 34 [off, onBit] []],
    [
    row 35 [off] []]] := by rfl

theorem request_eq : request OgBoxContentsBad.ifc OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.main_rows
    OgBoxContentsBad.start OgBoxContentsBad.result OgBoxContentsBad.after := rfl

theorem verdict_type : validate11 OgBoxContentsBad.g OgBoxContentsBad.ifc OgBoxContentsBad.own OgBoxContentsBad.ph
    OgBoxContentsBad.evidence 0 OgBoxContentsBad.start OgBoxContentsBad.main_rows OgBoxContentsBad.result OgBoxContentsBad.after = false :=
  OgBoxContentsBad.verdict

end Core0.OgBoxContentsBad.Contracts

namespace Core0.OgBoxField.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBoxField.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, unitT]), 4),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 16)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (0, [])) 7)),
    (.declare 1 8),
    (.eval (.call 3 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 9)),
    (.perform (.watch 3 (1, []) []) 10),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 11)),
    (.perform (.touch 3) 12),
    (.perform (.last 3) 13),
    (.perform (.last 3) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBoxField.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [(.record off off), off, hole] [],
    row 5 [(.record off off), off, hole] [((.lOpen .block), [])],
    row 6 [(.record off off), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit onBit), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit onBit), off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record off off), onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record off off), onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])],
    [
    row 15 [off, onBit] []],
    [
    row 16 [(.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgBoxField.ifc OgBoxField.own OgBoxField.ph OgBoxField.main_rows
    OgBoxField.start OgBoxField.result OgBoxField.after := rfl

theorem verdict_type : validate11 OgBoxField.g OgBoxField.ifc OgBoxField.own OgBoxField.ph
    OgBoxField.evidence 0 OgBoxField.start OgBoxField.main_rows OgBoxField.result OgBoxField.after = false :=
  OgBoxField.verdict

end Core0.OgBoxField.Contracts

namespace Core0.OgBranchLiveBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBranchLiveBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT unitT))) [intT, (.record intT (.record intT unitT)), (.record intT (.record intT unitT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) [(.record intT (.record intT unitT)), unitT, intT, (.record intT intT)]), 14),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT]), 36),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 44),
    ((OgSpec.descriptor [] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 49)]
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
    (.declare 4 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 31)),
    (.openRegion .block 20),
    (.perform (.watch 4 (1, [.Snd, .Fst]) []) 21),
    (.openRegion .block 22),
    (.declare 3 23),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (3, [])) 24)),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (1, [])) 25)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [.Fst])) 26)),
    (.fallTo 27),
    (.eval (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]) (.store (.Owner (4, [.Snd])) 28)),
    (.perform (.last 4) 29),
    (.perform (.last 4) 30),
    (.fallTo 34),
    (.openRegion .block 32),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 33)),
    (.fallTo 34)] ++
    [
    (.perform (.last 4) 35),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.declare 1 39),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 40)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 41)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 42),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 43),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBranchLiveBad.evidence = [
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
    row 14 [off, (.record off (.record off hole)), hole, off, (.record off off)] [],
    row 15 [off, (.record off (.record off hole)), hole, off, (.record off off)] [((.lOpen .block), [])],
    row 16 [off, (.record off (.record off hole)), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 17 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 19 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 31 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 20 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 32 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 21 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])] (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), [])] ++
    [
    row 33 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 22 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])] (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), []),
    row 34 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 23 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])] (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), []),
    row 35 [off, (.record onBit (.record onBit (.unit true))), hole, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 24 [off, (.record onBit (.record onBit (.unit true))), hole, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])] (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), [])],
    [
    row 36 [(.record off off), off] [],
    row 37 [(.record off off), off] [((.lOpen .block), [])],
    row 38 [(.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 39 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 40 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 41 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 42 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 43 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 44 [off, onBit] []],
    [
    row 45 [] []],
    [
    row 46 [off] []],
    [
    row 47 [off] []],
    [
    row 48 [onBit] []],
    [
    row 49 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgBranchLiveBad.ifc OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.main_rows
    OgBranchLiveBad.start OgBranchLiveBad.result OgBranchLiveBad.after := rfl

theorem verdict_type : validate11 OgBranchLiveBad.g OgBranchLiveBad.ifc OgBranchLiveBad.own OgBranchLiveBad.ph
    OgBranchLiveBad.evidence 0 OgBranchLiveBad.start OgBranchLiveBad.main_rows OgBranchLiveBad.result OgBranchLiveBad.after = false :=
  OgBranchLiveBad.verdict

end Core0.OgBranchLiveBad.Contracts
