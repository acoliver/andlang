import Pilot.BackfillOgBranchPartBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgBranchPartBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBranchPartBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT unitT))) [intT, (.record intT (.record intT unitT)), (.record intT (.record intT unitT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) [(.record intT (.record intT unitT)), unitT, (.record intT intT)]), 14),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT]), 32),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 40),
    ((OgSpec.descriptor [] (.owned intT) []), 41),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 42),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 43),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 44),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 45)]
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
    (.declare 3 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 26)),
    (.openRegion .block 20),
    (.perform (.watch 3 (1, [.Snd, .Fst]) []) 21),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (1, [])) 22)),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (3, [.Fst])) 23)),
    (.perform (.last 3) 24),
    (.perform (.last 3) 25),
    (.fallTo 29),
    (.openRegion .block 27),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [.Fst])) 28)),
    (.fallTo 29),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [.Snd])) 30)),
    (.perform (.last 3) 31),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 33),
    (.declare 0 34)] ++
    [
    (.declare 1 35),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 36)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 37)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 38),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 39),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBranchPartBad.evidence = [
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
    row 14 [off, (.record off (.record off hole)), hole, (.record off off)] [],
    row 15 [off, (.record off (.record off hole)), hole, (.record off off)] [((.lOpen .block), [])],
    row 16 [off, (.record off (.record off hole)), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 17 [off, (.record onBit (.record onBit (.unit true))), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, (.record onBit (.record onBit (.unit true))), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 19 [off, (.record onBit (.record onBit (.unit true))), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 26 [off, (.record onBit (.record onBit (.unit true))), hole, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 20 [off, (.record onBit (.record onBit (.unit true))), hole, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 27 [off, (.record onBit (.record onBit (.unit true))), hole, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 21 [off, (.record onBit (.record onBit (.unit true))), hole, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])] (([(3, (.loan (.loc (1, [.Snd, .Fst]))))], [(3, [])]), [])] ++
    [
    row 28 [off, (.record onBit (.record onBit (.unit true))), hole, (.record onBit off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 29 [off, (.record onBit (.record onBit (.unit true))), hole, (.record onBit off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 30 [off, (.record onBit (.record onBit (.unit true))), hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 31 [off, (.record onBit (.record onBit (.unit true))), hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]],
    [
    row 32 [(.record off off), off] [],
    row 33 [(.record off off), off] [((.lOpen .block), [])],
    row 34 [(.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 35 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 36 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 37 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 38 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 39 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 40 [off, onBit] []],
    [
    row 41 [] []],
    [
    row 42 [off] []],
    [
    row 43 [off] []],
    [
    row 44 [onBit] []],
    [
    row 45 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgBranchPartBad.ifc OgBranchPartBad.own OgBranchPartBad.ph OgBranchPartBad.main_rows
    OgBranchPartBad.start OgBranchPartBad.result OgBranchPartBad.after := rfl

theorem verdict_type : validate11 OgBranchPartBad.g OgBranchPartBad.ifc OgBranchPartBad.own OgBranchPartBad.ph
    OgBranchPartBad.evidence 0 OgBranchPartBad.start OgBranchPartBad.main_rows OgBranchPartBad.result OgBranchPartBad.after = false :=
  OgBranchPartBad.verdict

end Core0.OgBranchPartBad.Contracts

namespace Core0.OgBranchValue.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBranchValue.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT (.record intT intT)))))] (.owned intT) [intT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT]), 21),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT (.record intT (.record intT intT)))), intT, intT]), 36),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT (.record intT intT)))))] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [] (.owned intT) []), 49)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 6)),
    (.fallTo 20),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 8 13)),
    (.openRegion .block 9),
    (.declare 1 10),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 11)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 12)),
    (.fallTo 20),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst]))) (.store (.Owner (2, [])) 16)),
    (.declare 3 17)] ++
    [
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Snd]))) (.store (.Owner (3, [])) 18)),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 22),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (3 : Int)))]) (.test 23 27)),
    (.openRegion .block 24),
    (.declare 1 25),
    (.eval (.call 6 []) (.store (.Owner (1, [])) 26)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 28),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.test 29 32)),
    (.openRegion .block 30),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 34))] ++
    [
    (.fallTo 35),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (3 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (0, [])) 39)),
    (.declare 1 40),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 41)),
    (.declare 2 42),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 43)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 44),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 45),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBranchValue.evidence = [
    [
    row 1 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [],
    row 2 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 7 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 8 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 13 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 6 [(.record off (.record hole (.record off (.record off off)))), off, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 9 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 14 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 20 [(.record off (.record hole (.record off (.record off off)))), off, off, off, onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 10 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 15 [(.record off (.record hole (.record off (.record off off)))), off, off, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 11 [(.record off (.record hole (.record off (.record off off)))), onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 16 [(.record off (.record hole (.record off (.record off off)))), off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 12 [(.record off (.record hole (.record off (.record off off)))), onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 17 [(.record off (.record hole (.record off (.record off off)))), off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 18 [(.record off (.record hole (.record off (.record off off)))), off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 19 [(.record off (.record hole (.record off (.record off off)))), off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]],
    [
    row 21 [off, off, off] [],
    row 22 [off, off, off] [((.lOpen .block), [])],
    row 23 [off, off, off] [((.lOpen .block), [])],
    row 27 [off, off, off] [((.lOpen .block), [])],
    row 24 [off, off, off] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 28 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 25 [off, off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 29 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 32 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 26 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]] ++
    [
    row 30 [off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 33 [off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 31 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 34 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 35 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 36 [(.record off (.record hole (.record off (.record off off)))), off, off] [],
    row 37 [(.record off (.record hole (.record off (.record off off)))), off, off] [((.lOpen .block), [])],
    row 38 [(.record off (.record hole (.record off (.record off off)))), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 39 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 40 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 41 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 42 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 46 [(.record off (.record hole (.record off (.record off off))))] []],
    [
    row 47 [off, off] []],
    [
    row 48 [off, onBit] []],
    [
    row 49 [] []]] := by rfl

theorem request_eq : request OgBranchValue.ifc OgBranchValue.own OgBranchValue.ph OgBranchValue.main_rows
    OgBranchValue.start OgBranchValue.result OgBranchValue.after := rfl

theorem verdict_type : validate11 OgBranchValue.g OgBranchValue.ifc OgBranchValue.own OgBranchValue.ph
    OgBranchValue.evidence 0 OgBranchValue.start OgBranchValue.main_rows OgBranchValue.result OgBranchValue.after = true :=
  OgBranchValue.verdict

end Core0.OgBranchValue.Contracts

namespace Core0.OgBranchValueBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBranchValueBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT, intT]), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 24),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [] (.owned intT) []), 31),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 33)]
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
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 13 19)),
    (.openRegion .block 14),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 15)),
    (.perform (.touch 2) 16),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 17))] ++
    [
    (.perform (.last 2) 18),
    (.fallTo 22),
    (.openRegion .block 20),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (4, [])) 21)),
    (.fallTo 22),
    (.perform (.last 2) 23),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 25),
    (.declare 0 26),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 27)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 28)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBranchValueBad.evidence = [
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
    row 19 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 14 [off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 20 [off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 21 [off, onBit, hole, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 22 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 23 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]],
    [
    row 24 [off] [],
    row 25 [off] [((.lOpen .block), [])],
    row 26 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 27 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 29 [off] []],
    [
    row 30 [onBit] []],
    [
    row 31 [] []],
    [
    row 32 [off, onBit] []],
    [
    row 33 [off] []]] := by rfl

theorem request_eq : request OgBranchValueBad.ifc OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.main_rows
    OgBranchValueBad.start OgBranchValueBad.result OgBranchValueBad.after := rfl

theorem verdict_type : validate11 OgBranchValueBad.g OgBranchValueBad.ifc OgBranchValueBad.own OgBranchValueBad.ph
    OgBranchValueBad.evidence 0 OgBranchValueBad.start OgBranchValueBad.main_rows OgBranchValueBad.result OgBranchValueBad.after = false :=
  OgBranchValueBad.verdict

end Core0.OgBranchValueBad.Contracts

namespace Core0.OgBuiltLend.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltLend.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) [intT, intT]), 9),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, (.record intT intT))] (.owned intT) [intT, intT]), 21),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, (.record intT (.record intT unitT)), (.record intT intT), (.record intT intT), intT]), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 59),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 60),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 61),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 62),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 63),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 65)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.move (0, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.call 8 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 2 11),
    (.eval (.call 9 [(.lend (.Via 0 []))]) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 1 14),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 15)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 16)),
    (.fallTo 20)] ++
    [
    (.openRegion .block 18),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 22),
    (.declare 2 23),
    (.declare 3 24),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 25)),
    (.eval (.call 10 [(.lend (.Owner (3, []))), (.lend (.Via 1 [.Fst]))]) (.store (.Owner (2, [])) 26)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 28),
    (.declare 0 29),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 30)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3 : Int)))]) (.ignore 31)),
    (.declare 1 32),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (1, [])) 33)),
    (.declare 2 34)] ++
    [
    (.declare 5 35),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (5, [])) 36)),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [.Snd, .Fst])) 37)),
    (.eval (.call 2 [(.lend (.Owner (5, [])))]) (.store (.Owner (2, [])) 38)),
    (.declare 3 39),
    (.declare 6 40),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 41)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (6, [.Fst])) 42)),
    (.eval (.call 0 []) (.store (.Owner (6, [.Snd])) 43)),
    (.eval (.call 1 [(.lend (.Owner (6, [])))]) (.store (.Owner (3, [])) 44)),
    (.declare 4 45),
    (.declare 8 46),
    (.declare 7 47),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (7, [])) 48)),
    (.borrow .Shared (.Owner (0, [])) 49),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (7, [.Fst])) 50)),
    (.eval (.call 0 []) (.store (.Owner (7, [.Snd])) 51))] ++
    [
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 52)),
    (.endChild 53),
    (.fallTo 54),
    (.eval (.atom (.move (8, []))) (.store (.Owner (4, [])) 55)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 56),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 57),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 58),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltLend.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 5 [(.record off off), off] [],
    row 6 [(.record off off), off] [((.lOpen .block), [])],
    row 7 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 9 [(.record off (.record off hole)), off, off] [],
    row 10 [(.record off (.record off hole)), off, off] [((.lOpen .block), [])],
    row 11 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 12 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 17 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 13 [(.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 18 [(.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 14 [(.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 19 [(.record off (.record off hole)), off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 15 [(.record off (.record off hole)), onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 20 [(.record off (.record off hole)), off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 16 [(.record off (.record off hole)), onBit, onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 21 [off, (.record off off), off, off] [],
    row 22 [off, (.record off off), off, off] [((.lOpen .block), [])],
    row 23 [off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 24 [off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 25 [off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 26 [off, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 27 [off, off, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [],
    row 28 [off, off, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 29 [off, off, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [onBit, off, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 31 [onBit, off, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [onBit, off, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, onBit, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, onBit, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, onBit, off, off, off, (.record off (.record off hole)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [onBit, onBit, off, off, off, (.record onBit (.record onBit (.unit true))), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 37 [onBit, onBit, off, off, off, (.record onBit (.record onBit (.unit true))), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, onBit, onBit, off, off, (.record onBit (.record onBit (.unit true))), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, onBit, onBit, off, off, (.record onBit (.record onBit (.unit true))), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, onBit, onBit, off, off, (.record onBit (.record onBit (.unit true))), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, onBit, onBit, off, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, onBit, onBit, off, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, onBit, onBit, off, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 47 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, onBit, onBit, onBit, off, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, onBit, onBit, onBit, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, onBit, onBit, onBit, onBit, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 57 [onBit, onBit, onBit, onBit, onBit, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, onBit, onBit, onBit, (.record onBit (.record onBit (.unit true))), (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 4), (.retireLocal 6), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 59 [] []],
    [
    row 60 [off] []],
    [
    row 61 [onBit] []],
    [
    row 62 [off, onBit] []],
    [
    row 63 [(.record off (.record off hole))] []],
    [
    row 64 [off, off] []],
    [
    row 65 [off, onBit] []]] := by rfl

theorem request_eq : request OgBuiltLend.ifc OgBuiltLend.own OgBuiltLend.ph OgBuiltLend.main_rows
    OgBuiltLend.start OgBuiltLend.result OgBuiltLend.after := rfl

theorem verdict_type : validate11 OgBuiltLend.g OgBuiltLend.ifc OgBuiltLend.own OgBuiltLend.ph
    OgBuiltLend.evidence 0 OgBuiltLend.start OgBuiltLend.main_rows OgBuiltLend.result OgBuiltLend.after = true :=
  OgBuiltLend.verdict

end Core0.OgBuiltLend.Contracts

namespace Core0.OgBuiltLendBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltLendBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, (.record intT intT))] (.owned intT) [intT, intT]), 6),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT intT), intT]), 12),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 31),
    ((OgSpec.descriptor [] (.owned intT) []), 32)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 2 8),
    (.declare 3 9),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 10)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.lend (.Via 1 [.Fst]))]) (.store (.Owner (2, [])) 11)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 0 14),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 15)),
    (.declare 1 16),
    (.declare 3 17)] ++
    [
    (.declare 2 18),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 19)),
    (.borrow .Shared (.Owner (0, [])) 20),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [.Fst])) 21)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd])) 22)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 23)),
    (.endChild 24),
    (.fallTo 25),
    (.eval (.atom (.move (3, []))) (.store (.Owner (1, [])) 26)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 27),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltLendBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, (.record off off), off, off] [],
    row 7 [off, (.record off off), off, off] [((.lOpen .block), [])],
    row 8 [off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 10 [off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 11 [off, (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 12 [off, off, (.record off off), off] [],
    row 13 [off, off, (.record off off), off] [((.lOpen .block), [])],
    row 14 [off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 18 [onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 19 [onBit, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 20 [onBit, off, (.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 28 [off, onBit] []],
    [
    row 29 [off] []],
    [
    row 30 [onBit] []],
    [
    row 31 [off, off] []],
    [
    row 32 [] []]] := by rfl

theorem request_eq : request OgBuiltLendBad.ifc OgBuiltLendBad.own OgBuiltLendBad.ph OgBuiltLendBad.main_rows
    OgBuiltLendBad.start OgBuiltLendBad.result OgBuiltLendBad.after := rfl

theorem verdict_type : validate11 OgBuiltLendBad.g OgBuiltLendBad.ifc OgBuiltLendBad.own OgBuiltLendBad.ph
    OgBuiltLendBad.evidence 0 OgBuiltLendBad.start OgBuiltLendBad.main_rows OgBuiltLendBad.result OgBuiltLendBad.after = false :=
  OgBuiltLendBad.verdict

end Core0.OgBuiltLendBad.Contracts

namespace Core0.OgBuiltTake.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltTake.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, (.record intT (.record (.record intT intT) (.record intT unitT)))), (.byTake, (.record intT intT))] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 13),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, (.record intT (.record (.record intT intT) (.record intT unitT))), (.record intT (.record (.record intT intT) (.record intT unitT))), (.record intT (.record (.record intT intT) (.record intT unitT))), (.record intT intT)]), 17),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) (.record intT unitT))))] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 49),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 50),
    ((OgSpec.descriptor [] (.owned intT) []), 51),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record intT intT) (.record intT unitT))))] (.owned unitT) []), 52),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 53)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.test 4 9)),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (2, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (1, [.Fst])))]) (.store (.Owner (3, [])) 8)),
    (.fallTo 12),
    (.openRegion .block 10),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (3, [])) 11)),
    (.fallTo 12),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 14),
    (.declare 1 15),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 16)),
    (.eval (.atom (.move (1, []))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 0 19),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 20)),
    (.declare 1 21),
    (.eval (.call 7 []) (.store (.Owner (1, [])) 22)),
    (.declare 2 23),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (2, [])) 24)),
    (.declare 5 25),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (5, [])) 26)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (5, [.Snd, .Fst, .Fst])) 27)),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [.Snd, .Fst, .Snd])) 28)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 29)),
    (.declare 6 30),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (6, [])) 31)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [.Snd, .Snd, .Fst])) 32)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 33)),
    (.declare 3 34)] ++
    [
    (.eval (.call 7 []) (.store (.Owner (3, [])) 35)),
    (.declare 4 36),
    (.declare 7 37),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (7, [])) 38)),
    (.declare 8 39),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (8, [])) 40)),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (7, [.Snd, .Snd, .Fst])) 41)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (8, [.Fst])) 42)),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (8, [.Snd])) 43)),
    (.eval (.call 0 [(.takeMove (7, [])), (.takeMove (8, []))]) (.store (.Owner (4, [])) 44)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 45),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.ignore 46)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltTake.evidence = [
    [
    row 1 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [],
    row 2 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [((.lOpen .block), [])],
    row 3 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 9 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 10 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 6 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 11 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 7 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3)])]] ++
    [
    row 12 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), off, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [(.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit), onBit, onBit] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 13 [off, off] [],
    row 14 [off, off] [((.lOpen .block), [])],
    row 15 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 16 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 17 [off, off, off, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [],
    row 18 [off, off, off, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [])],
    row 19 [off, off, off, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [onBit, off, off, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [onBit, off, off, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [onBit, onBit, off, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 23 [onBit, onBit, off, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 24 [onBit, onBit, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, onBit, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, onBit, onBit, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 27 [onBit, off, onBit, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 28 [onBit, off, onBit, off, off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 29 [onBit, off, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [onBit, off, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 31 [onBit, off, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 32 [onBit, off, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, off, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, off, onBit, off, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 37 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record off off)] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, off, onBit, onBit, off, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true)))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, off, onBit, onBit, onBit, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, off, onBit, onBit, onBit, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, off, onBit, onBit, onBit, (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off (.record (.record off off) (.record off hole))), (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 47 [off, off] []],
    [
    row 48 [(.record off (.record (.record off off) (.record off hole)))] []],
    [
    row 49 [off] []],
    [
    row 50 [onBit] []],
    [
    row 51 [] []],
    [
    row 52 [off, (.record onBit (.record (.record onBit onBit) (.record onBit (.unit true))))] []],
    [
    row 53 [off, onBit] []]] := by rfl

theorem request_eq : request OgBuiltTake.ifc OgBuiltTake.own OgBuiltTake.ph OgBuiltTake.main_rows
    OgBuiltTake.start OgBuiltTake.result OgBuiltTake.after := rfl

theorem verdict_type : validate11 OgBuiltTake.g OgBuiltTake.ifc OgBuiltTake.own OgBuiltTake.ph
    OgBuiltTake.evidence 0 OgBuiltTake.start OgBuiltTake.main_rows OgBuiltTake.result OgBuiltTake.after = true :=
  OgBuiltTake.verdict

end Core0.OgBuiltTake.Contracts

namespace Core0.OgBuiltTakeBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltTakeBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record (.record intT intT) unitT)))] (.owned intT) []), 4),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, (.record intT (.record (.record intT intT) unitT))]), 6),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 22),
    ((OgSpec.descriptor [] (.owned intT) []), 23)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 7),
    (.declare 3 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 9)),
    (.declare 0 10),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 11)),
    (.perform (.watch 1 (0, []) []) 12),
    (.declare 2 13),
    (.declare 4 14),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))) (.store (.Owner (4, [])) 15)),
    (.eval (.call 4 []) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 16)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 17))] ++
    [
    (.eval (.call 1 [(.takeMove (4, []))]) (.store (.Owner (2, [])) 18)),
    (.perform (.touch 1) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltTakeBad.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [(.record onBit (.record (.record onBit onBit) (.unit true)))] [],
    row 5 [(.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [])]],
    [
    row 6 [off, hole, off, off, (.record off (.record (.record off off) hole))] [],
    row 7 [off, hole, off, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [])],
    row 8 [off, hole, off, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 9 [off, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 10 [off, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 11 [onBit, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 12 [onBit, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 13 [onBit, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 14 [onBit, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, off, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 16 [onBit, hole, off, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 22 [off] []],
    [
    row 23 [] []]] := by rfl

theorem request_eq : request OgBuiltTakeBad.ifc OgBuiltTakeBad.own OgBuiltTakeBad.ph OgBuiltTakeBad.main_rows
    OgBuiltTakeBad.start OgBuiltTakeBad.result OgBuiltTakeBad.after := rfl

theorem verdict_type : validate11 OgBuiltTakeBad.g OgBuiltTakeBad.ifc OgBuiltTakeBad.own OgBuiltTakeBad.ph
    OgBuiltTakeBad.evidence 0 OgBuiltTakeBad.start OgBuiltTakeBad.main_rows OgBuiltTakeBad.result OgBuiltTakeBad.after = false :=
  OgBuiltTakeBad.verdict

end Core0.OgBuiltTakeBad.Contracts

namespace Core0.OgBuiltTakeMethod.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltTakeMethod.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, unitT, intT, (.record intT (.record (.record intT intT) unitT))]), 5),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byTake, (.record intT (.record (.record intT intT) unitT)))] (.owned unitT) []), 23),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record intT intT) unitT)))] (.owned unitT) []), 29)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 8)),
    (.declare 0 9),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 10)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 11)),
    (.declare 1 12),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 13)),
    (.perform (.watch 2 (1, []) []) 14),
    (.declare 4 15),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))) (.store (.Owner (4, [])) 16)),
    (.eval (.call 5 []) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 17))] ++
    [
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 18)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 19)),
    (.perform (.touch 2) 20),
    (.perform (.last 2) 21),
    (.perform (.last 2) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 24),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst])), (.takeMove (1, []))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltTakeMethod.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off off), off, hole, off, (.record off (.record (.record off off) hole))] [],
    row 6 [(.record off off), off, hole, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [])],
    row 7 [(.record off off), off, hole, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [(.record off off), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 9 [(.record off off), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 10 [(.record onBit off), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 11 [(.record onBit onBit), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 12 [(.record onBit onBit), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 13 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 14 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 15 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 16 [(.record onBit onBit), onBit, hole, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 17 [(.record onBit onBit), onBit, hole, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 18 [(.record onBit onBit), onBit, hole, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 19 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 20 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 21 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 22 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 23 [(.record off off), (.record onBit (.record (.record onBit onBit) (.unit true)))] [],
    row 24 [(.record off off), (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [])],
    row 25 [(.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [])]],
    [
    row 26 [off] []],
    [
    row 27 [onBit] []],
    [
    row 28 [] []],
    [
    row 29 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] []]] := by rfl

theorem request_eq : request OgBuiltTakeMethod.ifc OgBuiltTakeMethod.own OgBuiltTakeMethod.ph OgBuiltTakeMethod.main_rows
    OgBuiltTakeMethod.start OgBuiltTakeMethod.result OgBuiltTakeMethod.after := rfl

theorem verdict_type : validate11 OgBuiltTakeMethod.g OgBuiltTakeMethod.ifc OgBuiltTakeMethod.own OgBuiltTakeMethod.ph
    OgBuiltTakeMethod.evidence 0 OgBuiltTakeMethod.start OgBuiltTakeMethod.main_rows OgBuiltTakeMethod.result OgBuiltTakeMethod.after = true :=
  OgBuiltTakeMethod.verdict

end Core0.OgBuiltTakeMethod.Contracts

namespace Core0.OgBuiltTakeMethodBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltTakeMethodBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, unitT, intT, (.record intT (.record (.record intT intT) unitT))]), 4),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byTake, (.record intT (.record (.record intT intT) unitT)))] (.owned unitT) []), 22),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 25),
    ((OgSpec.descriptor [] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record intT intT) unitT)))] (.owned unitT) []), 27)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 3 6),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 7)),
    (.declare 0 8),
    (.eval (.call 4 []) (.store (.Owner (0, [.Fst])) 9)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [.Snd])) 10)),
    (.declare 1 11),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 12)),
    (.perform (.watch 2 (1, []) []) 13),
    (.declare 4 14),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))) (.store (.Owner (4, [])) 15)),
    (.eval (.call 4 []) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 16)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 17))] ++
    [
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 18)),
    (.perform (.touch 2) 19),
    (.perform (.last 2) 20),
    (.perform (.last 2) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 23),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst])), (.takeMove (1, []))]) (.ignore 24)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltTakeMethodBad.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [(.record off off), off, hole, off, (.record off (.record (.record off off) hole))] [],
    row 5 [(.record off off), off, hole, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [])],
    row 6 [(.record off off), off, hole, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 7 [(.record off off), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [(.record off off), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 9 [(.record onBit off), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 10 [(.record onBit onBit), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 11 [(.record onBit onBit), off, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 12 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 13 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 14 [(.record onBit onBit), onBit, hole, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 15 [(.record onBit onBit), onBit, hole, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 16 [(.record onBit onBit), onBit, hole, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])],
    [
    row 22 [(.record off off), (.record onBit (.record (.record onBit onBit) (.unit true)))] [],
    row 23 [(.record off off), (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [])],
    row 24 [(.record off off), (.record off (.record (.record off off) hole))] [((.lOpen .block), [])]],
    [
    row 25 [off] []],
    [
    row 26 [] []],
    [
    row 27 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] []]] := by rfl

theorem request_eq : request OgBuiltTakeMethodBad.ifc OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph OgBuiltTakeMethodBad.main_rows
    OgBuiltTakeMethodBad.start OgBuiltTakeMethodBad.result OgBuiltTakeMethodBad.after := rfl

theorem verdict_type : validate11 OgBuiltTakeMethodBad.g OgBuiltTakeMethodBad.ifc OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph
    OgBuiltTakeMethodBad.evidence 0 OgBuiltTakeMethodBad.start OgBuiltTakeMethodBad.main_rows OgBuiltTakeMethodBad.result OgBuiltTakeMethodBad.after = false :=
  OgBuiltTakeMethodBad.verdict

end Core0.OgBuiltTakeMethodBad.Contracts

namespace Core0.OgBuiltTakeMoved.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltTakeMoved.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, (.record intT (.record (.record intT intT) unitT))]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 18),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record intT intT) unitT)))] (.owned unitT) []), 19)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.declare 2 8),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 9)),
    (.declare 4 10),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (4, [.Snd, .Fst, .Fst])) 12)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [.Snd, .Fst, .Snd])) 13)),
    (.eval (.call 2 [(.lend (.Owner (2, []))), (.takeMove (4, []))]) (.ignore 14)),
    (.perform (.touch 1) 15),
    (.perform (.last 1) 16),
    (.perform (.last 1) 17)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltTakeMoved.evidence = [
    [
    row 1 [off, hole, off, off, (.record off (.record (.record off off) hole))] [],
    row 2 [off, hole, off, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [])],
    row 3 [off, hole, off, off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 8 [onBit, hole, off, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 10 [onBit, hole, onBit, onBit, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit, onBit, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 18 [] []],
    [
    row 19 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] []]] := by rfl

theorem request_eq : request OgBuiltTakeMoved.ifc OgBuiltTakeMoved.own OgBuiltTakeMoved.ph OgBuiltTakeMoved.main_rows
    OgBuiltTakeMoved.start OgBuiltTakeMoved.result OgBuiltTakeMoved.after := rfl

theorem verdict_type : validate11 OgBuiltTakeMoved.g OgBuiltTakeMoved.ifc OgBuiltTakeMoved.own OgBuiltTakeMoved.ph
    OgBuiltTakeMoved.evidence 0 OgBuiltTakeMoved.start OgBuiltTakeMoved.main_rows OgBuiltTakeMoved.result OgBuiltTakeMoved.after = false :=
  OgBuiltTakeMoved.verdict

end Core0.OgBuiltTakeMoved.Contracts
