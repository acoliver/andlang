import Pilot.BackfillOgTempIsCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgTempIs.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTempIs.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [intT, intT, intT, (.record intT (.record unitT intT)), (.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT (.record intT unitT)))) [(.record intT (.record intT (.record intT unitT))), (.record intT (.record intT (.record intT unitT)))]), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 34),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT]), 38),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT, intT]), 48),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 72),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 73),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record unitT intT)))] (.owned intT) []), 74),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record intT (.record intT unitT))))] (.owned intT) []), 75),
    ((OgSpec.descriptor [] (.owned intT) []), 76),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 77),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 78)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 6)),
    (.declare 4 7),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.test 10 20)),
    (.openRegion .block 11),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.test 12 17)),
    (.openRegion .block 13),
    (.declare 5 14),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (5, [])) 15)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (5, [.Snd, .Snd])) 16)),
    (.eval (.atom (.move (5, []))) .give)] ++
    [
    (.fallTo 18),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 19)),
    .continueLoop,
    (.fallTo 21),
    (.declare 6 22),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (6, [])) 23)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 25),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 26 31)),
    (.openRegion .block 27),
    (.declare 1 28),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 30)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 32),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (2, [])) 33)),
    (.eval (.atom (.move (2, []))) .give)] ++
    [
    (.openRegion .block 35),
    (.declare 2 36),
    (.eval (.call 8 [(.takeExpr (.call 0 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]))]) (.store (.Owner (2, [])) 37)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 39),
    (.declare 3 40),
    (.declare 4 41),
    (.eval (.call 8 [(.takeExpr (.call 0 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]))]) (.store (.Owner (4, [])) 42)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 43 46)),
    (.openRegion .block 44),
    (.eval (.call 9 [(.takeExpr (.call 1 [(.lend (.Via 2 []))]))]) (.store (.Owner (4, [])) 45)),
    (.fallTo 46),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (3, [])) 47)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 49),
    (.declare 0 50),
    (.eval (.call 10 []) (.store (.Owner (0, [])) 51))] ++
    [
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3 : Int)))]) (.ignore 52)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5 : Int)))]) (.ignore 53)),
    (.declare 1 54),
    (.declare 4 55),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (4, [])) 56)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (1, [])) 57)),
    (.declare 2 58),
    (.declare 5 59),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (5, [])) 60)),
    (.declare 6 61),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [])) 62)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (5, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 63)),
    (.declare 3 64),
    (.declare 7 65),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (7, [])) 66)),
    (.eval (.call 12 [(.takeExpr (.call 9 [(.takeExpr (.call 1 [(.lend (.Owner (7, [])))]))]))]) (.store (.Owner (3, [])) 67)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 68)] ++
    [
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 69),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 70),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTempIs.evidence = [
    [
    row 1 [off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [],
    row 2 [off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, off, onBit, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, off, onBit, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 6 [off, off, onBit, onBit, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3)])],
    row 7 [off, off, onBit, onBit, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 8 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 9 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 10 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]] ++
    [
    row 20 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 11 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 21 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 12 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 17 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 22 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 13 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 18 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 23 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 14 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]] ++
    [
    row 19 [off, off, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 15 [off, off, onBit, onBit, onBit, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])],
    row 16 [off, off, onBit, onBit, onBit, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3)])]],
    [
    row 24 [off, (.record off (.record off (.record off hole))), (.record off (.record off (.record off hole)))] [],
    row 25 [off, (.record off (.record off (.record off hole))), (.record off (.record off (.record off hole)))] [((.lOpen .block), [])],
    row 26 [off, (.record off (.record off (.record off hole))), (.record off (.record off (.record off hole)))] [((.lOpen .block), [])],
    row 31 [off, (.record off (.record off (.record off hole))), (.record off (.record off (.record off hole)))] [((.lOpen .block), [])],
    row 27 [off, (.record off (.record off (.record off hole))), (.record off (.record off (.record off hole)))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 32 [off, (.record off (.record off (.record off hole))), (.record off (.record off (.record off hole)))] [((.lOpen .block), [(.retireLocal 2)])],
    row 28 [off, (.record off (.record off (.record off hole))), (.record off (.record off (.record off hole)))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 33 [off, (.record off (.record off (.record off hole))), (.record onBit (.record onBit (.record onBit (.unit true))))] [((.lOpen .block), [(.retireLocal 2)])],
    row 29 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), (.record off (.record off (.record off hole)))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 30 [off, (.record onBit (.record onBit (.record onBit (.unit true)))), (.record off (.record off (.record off hole)))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 34 [off, off, off] [],
    row 35 [off, off, off] [((.lOpen .block), [])],
    row 36 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 37 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 38 [off, off, off, off, off] [],
    row 39 [off, off, off, off, off] [((.lOpen .block), [])],
    row 40 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 41 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 42 [off, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 43 [off, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 46 [off, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 44 [off, off, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 47 [off, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 45 [off, off, off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 48 [off, off, off, off, off, off, off, off] [],
    row 49 [off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 50 [off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 51 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 52 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 53 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 54 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, off, off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [onBit, onBit, off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 58 [onBit, onBit, off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, onBit, onBit, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, onBit, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, onBit, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, onBit, off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 68 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 71 [off] []],
    [
    row 72 [off, off] []],
    [
    row 73 [off, onBit] []],
    [
    row 74 [(.record onBit (.record (.unit true) onBit))] []],
    [
    row 75 [(.record onBit (.record onBit (.record onBit (.unit true))))] []],
    [
    row 76 [] []],
    [
    row 77 [off, onBit] []],
    [
    row 78 [onBit] []]] := by rfl

theorem request_eq : request OgTempIs.ifc OgTempIs.own OgTempIs.ph OgTempIs.main_rows
    OgTempIs.start OgTempIs.result OgTempIs.after := rfl

theorem verdict_type : validate11 OgTempIs.g OgTempIs.ifc OgTempIs.own OgTempIs.ph
    OgTempIs.evidence 0 OgTempIs.start OgTempIs.main_rows OgTempIs.result OgTempIs.after = true :=
  OgTempIs.verdict

end Core0.OgTempIs.Contracts

namespace Core0.OgTempIsBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTempIsBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT (.record unitT intT))) [(.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 5),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT (.record unitT intT))) []), 19),
    ((OgSpec.descriptor [] (.owned intT) []), 20),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 21),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record unitT intT)))] (.owned intT) []), 22)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 8)),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeExpr (.call 3 []))]) (.ignore 11)),
    (.perform (.watch 1 (0, []) []) 12),
    (.declare 2 13),
    (.eval (.call 5 [(.takeExpr (.call 0 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (2, [])) 14)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 15),
    (.perform (.touch 1) 16),
    (.perform (.last 1) 17)] ++
    [
    (.perform (.last 1) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTempIsBad.evidence = [
    [
    row 1 [off, (.record off (.record hole off))] [],
    row 2 [off, (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, hole, off, off] [],
    row 6 [off, hole, off, off] [((.lOpen .block), [])],
    row 7 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 9 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 10 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 11 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 12 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 13 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 19 [off] []],
    [
    row 20 [] []],
    [
    row 21 [off, onBit] []],
    [
    row 22 [(.record onBit (.record (.unit true) onBit))] []]] := by rfl

theorem request_eq : request OgTempIsBad.ifc OgTempIsBad.own OgTempIsBad.ph OgTempIsBad.main_rows
    OgTempIsBad.start OgTempIsBad.result OgTempIsBad.after := rfl

theorem verdict_type : validate11 OgTempIsBad.g OgTempIsBad.ifc OgTempIsBad.own OgTempIsBad.ph
    OgTempIsBad.evidence 0 OgTempIsBad.start OgTempIsBad.main_rows OgTempIsBad.result OgTempIsBad.after = false :=
  OgTempIsBad.verdict

end Core0.OgTempIsBad.Contracts

namespace Core0.OgTempScrutinee.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTempScrutinee.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT (.record intT (.record intT intT))))) [(.record intT (.record unitT (.record intT (.record intT intT)))), (.record intT (.record unitT (.record intT (.record intT intT))))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT, (.record intT (.record unitT (.record intT (.record intT intT))))]), 13),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record unitT (.record intT (.record intT intT)))), intT, (.record intT (.record unitT (.record intT (.record intT intT)))), intT, (.record intT (.record unitT (.record intT (.record intT intT))))]), 33),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 60),
    ((OgSpec.descriptor [] (.owned intT) []), 61),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT (.record intT intT)))))] (.owned intT) []), 62),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 63)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (2 : Int)))]) (.test 3 8)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 []) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 7)),
    (.eval (.atom (.move (1, []))) .give),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (2, [])) 10)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (2, [.Snd, .Snd, .Snd, .Fst])) 11)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (2, [.Snd, .Snd, .Snd, .Snd])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 3 15),
    (.declare 4 16),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 17))] ++
    [
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 18 21)),
    (.openRegion .block 19),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 20)),
    (.fallTo 32),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 22 25)),
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 24)),
    (.fallTo 32),
    (.openRegion .block 26),
    (.declare 1 27),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd, .Snd, .Fst])))) (.store (.Owner (1, [])) 28)),
    (.declare 2 29),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (2, [])) 30)),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 31)),
    (.fallTo 32),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 34)] ++
    [
    (.declare 0 35),
    (.declare 3 36),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 37)),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (0, [])) 38)),
    (.declare 4 39),
    (.declare 5 40),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [])) 41)),
    (.eval (.call 0 [(.lend (.Owner (5, [])))]) (.store (.Owner (4, [])) 42)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 43 48)),
    (.openRegion .block 44),
    (.declare 1 45),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd, .Snd, .Fst])))) (.store (.Owner (1, [])) 46)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 47)),
    (.fallTo 48),
    (.declare 2 49),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (2, [])) 50)),
    (.declare 6 51)] ++
    [
    (.eval (.atom (.move (2, []))) (.store (.Owner (6, [])) 52)),
    (.eval (.call 5 [(.lend (.Owner (6, [])))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (0, [])) 55)),
    (.fallTo 58),
    (.openRegion .block 57),
    (.fallTo 58),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 59),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTempScrutinee.evidence = [
    [
    row 1 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [],
    row 2 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 8 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 4 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 9 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 10 [off, (.record off (.record hole (.record off (.record off off)))), (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 2)])],
    row 6 [off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 11 [off, (.record off (.record hole (.record off (.record off off)))), (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 7 [off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 12 [off, (.record off (.record hole (.record off (.record off off)))), (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 13 [off, off, off, off, (.record off (.record hole (.record off (.record off off))))] [],
    row 14 [off, off, off, off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 15 [off, off, off, off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 3)])],
    row 16 [off, off, off, off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 17 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 18 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 21 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 19 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 22 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 25 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]] ++
    [
    row 20 [off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 23 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 26 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 32 [off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 24 [off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 27 [off, off, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 28 [off, onBit, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 29 [off, onBit, off, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 30 [off, onBit, onBit, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 31 [off, onBit, onBit, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 33 [off, off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [],
    row 34 [off, off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 35 [off, off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 36 [off, off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 37 [off, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 38 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])],
    row 39 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 40 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record off (.record hole (.record off (.record off off)))), off, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 41 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record off (.record hole (.record off (.record off off)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 42 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]] ++
    [
    row 43 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 48 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 44 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 49 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 45 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 50 [onBit, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 46 [onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 51 [onBit, off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 47 [onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 52 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]] ++
    [
    row 53 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 56 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 54 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 57 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 55 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 58 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])],
    row 59 [onBit, off, (.record off (.record hole (.record off (.record off off)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0)])]],
    [
    row 60 [off, onBit] []],
    [
    row 61 [] []],
    [
    row 62 [(.record off (.record hole (.record off (.record off off))))] []],
    [
    row 63 [off, off] []]] := by rfl

theorem request_eq : request OgTempScrutinee.ifc OgTempScrutinee.own OgTempScrutinee.ph OgTempScrutinee.main_rows
    OgTempScrutinee.start OgTempScrutinee.result OgTempScrutinee.after := rfl

theorem verdict_type : validate11 OgTempScrutinee.g OgTempScrutinee.ifc OgTempScrutinee.own OgTempScrutinee.ph
    OgTempScrutinee.evidence 0 OgTempScrutinee.start OgTempScrutinee.main_rows OgTempScrutinee.result OgTempScrutinee.after = true :=
  OgTempScrutinee.verdict

end Core0.OgTempScrutinee.Contracts

namespace Core0.OgTempScrutineeBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTempScrutineeBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT (.record intT unitT))) [(.record intT (.record intT unitT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 6),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, (.record intT (.record intT unitT))]), 10),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 31),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 35)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 9)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 11),
    (.declare 3 12),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 13)),
    (.declare 0 14),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 15)),
    (.perform (.watch 1 (0, []) []) 16),
    (.declare 4 17)] ++
    [
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 18)),
    (.eval (.call 7 [(.lend (.Owner (4, [])))]) (.test 19 21)),
    (.openRegion .block 20),
    (.fallTo 28),
    (.openRegion .block 22),
    (.declare 2 23),
    (.perform (.touch 1) 24),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 25)),
    (.perform (.last 1) 26),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 27),
    (.fallTo 28),
    (.perform (.last 1) 29),
    (.perform (.last 1) 30),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTempScrutineeBad.evidence = [
    [
    row 1 [off, (.record off (.record off hole))] [],
    row 2 [off, (.record off (.record off hole))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record off hole))] [((.lOpen .block), [])],
    row 4 [off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, (.record onBit (.record onBit (.unit true)))] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, off] [],
    row 7 [off, off] [((.lOpen .block), [])],
    row 8 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 10 [off, hole, off, off, (.record off (.record off hole))] [],
    row 11 [off, hole, off, off, (.record off (.record off hole))] [((.lOpen .block), [])],
    row 12 [off, hole, off, off, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 13 [off, hole, off, onBit, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 3)])],
    row 14 [off, hole, off, onBit, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 15 [onBit, hole, off, onBit, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 16 [onBit, hole, off, onBit, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, off, onBit, (.record off (.record off hole))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 31 [off] []],
    [
    row 32 [off] []],
    [
    row 33 [onBit] []],
    [
    row 34 [] []],
    [
    row 35 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgTempScrutineeBad.ifc OgTempScrutineeBad.own OgTempScrutineeBad.ph OgTempScrutineeBad.main_rows
    OgTempScrutineeBad.start OgTempScrutineeBad.result OgTempScrutineeBad.after := rfl

theorem verdict_type : validate11 OgTempScrutineeBad.g OgTempScrutineeBad.ifc OgTempScrutineeBad.own OgTempScrutineeBad.ph
    OgTempScrutineeBad.evidence 0 OgTempScrutineeBad.start OgTempScrutineeBad.main_rows OgTempScrutineeBad.result OgTempScrutineeBad.after = false :=
  OgTempScrutineeBad.verdict

end Core0.OgTempScrutineeBad.Contracts

namespace Core0.OgTempScrutineeCapture.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTempScrutineeCapture.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, (.record intT (.record unitT unitT))]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT unitT)))] (.owned intT) []), 28)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.declare 2 6),
    (.openRegion .block 7),
    (.openRegion .block 8),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 9)),
    (.fallTo 10),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.unit ()))))) (.store (.Owner (2, [])) 11)),
    (.fallTo 12),
    (.eval (.call 4 [(.lend (.Owner (2, [])))]) (.test 13 20)),
    (.openRegion .block 14),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 15)),
    (.openRegion .block 16),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 17))] ++
    [
    (.fallTo 18),
    (.perform (.last 2) 19),
    (.fallTo 22),
    (.openRegion .block 21),
    (.fallTo 22),
    (.perform (.last 2) 23),
    (.perform (.last 2) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTempScrutineeCapture.evidence = [
    [
    row 1 [off, hole, (.record off (.record hole hole))] [],
    row 2 [off, hole, (.record off (.record hole hole))] [((.lOpen .block), [])],
    row 3 [off, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 6 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 7 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 8 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 9 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 10 [onBit, hole, (.record off (.record hole hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 11 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 12 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 13 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 20 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 14 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 21 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 22 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 23 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 24 [onBit, hole, (.record onBit (.record (.unit true) (.unit true)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]],
    [
    row 25 [] []],
    [
    row 26 [off] []],
    [
    row 27 [off] []],
    [
    row 28 [(.record off (.record hole hole))] []]] := by rfl

theorem request_eq : request OgTempScrutineeCapture.ifc OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.main_rows
    OgTempScrutineeCapture.start OgTempScrutineeCapture.result OgTempScrutineeCapture.after := rfl

theorem verdict_type : validate11 OgTempScrutineeCapture.g OgTempScrutineeCapture.ifc OgTempScrutineeCapture.own OgTempScrutineeCapture.ph
    OgTempScrutineeCapture.evidence 0 OgTempScrutineeCapture.start OgTempScrutineeCapture.main_rows OgTempScrutineeCapture.result OgTempScrutineeCapture.after = false :=
  OgTempScrutineeCapture.verdict

end Core0.OgTempScrutineeCapture.Contracts

namespace Core0.OgTextBuiltin.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTextBuiltin.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [(.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT]), 12),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT, intT, intT]), 22),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record unitT intT)), intT, intT, intT]), 42),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 58),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 59),
    ((OgSpec.descriptor [] (.owned intT) []), 60),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 61),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 62),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 63),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 64)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.copyInt (.Via 0 []))) (.test 4 8)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (2, [])) 6)),
    (.eval (.call 4 [(.lend (.Via 1 []))]) (.store (.Owner (2, [.Snd, .Snd])) 7)),
    (.fallTo 11),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (2, [])) 10)),
    (.fallTo 11),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 13),
    (.declare 1 14),
    (.declare 2 15),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 16)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 20 17))] ++
    [
    (.openRegion .block 18),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))])), (.takeLiteral (.int (3 : Int)))]) (.store (.Owner (2, [])) 19)),
    (.fallTo 20),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (1, [])) 21)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 23),
    (.declare 4 24),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 25)),
    (.declare 1 26),
    (.eval (.call 6 []) (.store (.Owner (1, [])) 27)),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 28)),
    (.perform (.watch 2 (1, []) []) 29),
    (.declare 3 30),
    (.perform (.touch 2) 31),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 32)),
    (.perform (.touch 2) 33),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 34 37))] ++
    [
    (.openRegion .block 35),
    (.eval (.call 8 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 36)),
    (.fallTo 37),
    (.perform (.last 2) 38),
    (.declare 5 39),
    (.eval (.call 8 [(.lend (.Owner (3, []))), (.takeExpr (.call 4 [(.lend (.Via 0 []))]))]) (.store (.Owner (5, [])) 40)),
    (.perform (.last 2) 41),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 43),
    (.declare 3 44),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 45)),
    (.declare 0 46),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 47)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeExpr (.call 6 []))]) (.ignore 48)),
    (.declare 1 49),
    (.declare 4 50),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [])) 51))] ++
    [
    (.eval (.call 0 [(.lend (.Owner (4, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 52)),
    (.declare 2 53),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (2, [])) 54)),
    (.eval (.call 10 [(.lend (.Owner (1, [])))]) (.ignore 55)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 56),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 57)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTextBuiltin.evidence = [
    [
    row 1 [off, off, (.record off (.record hole off))] [],
    row 2 [off, off, (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [off, off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [off, off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, off, (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, off, (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 6 [off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 10 [off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 7 [off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 11 [off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 12 [off, off, off] [],
    row 13 [off, off, off] [((.lOpen .block), [])],
    row 14 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 15 [off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 16 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 20 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 17 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 21 [off, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 18 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 19 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 22 [off, off, hole, off, off, off] [],
    row 23 [off, off, hole, off, off, off] [((.lOpen .block), [])],
    row 24 [off, off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 25 [off, off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 26 [off, off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 27 [off, onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 28 [off, onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 29 [off, onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 30 [off, onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 31 [off, onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])] ++
    [
    row 32 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 33 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 34 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 37 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 35 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 38 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 36 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(2, (.loan (.loc (1, []))))], [(2, [])]), []),
    row 39 [off, onBit, hole, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 40 [off, onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])],
    row 41 [off, onBit, hole, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 42 [off, (.record off (.record hole off)), off, off, off] [],
    row 43 [off, (.record off (.record hole off)), off, off, off] [((.lOpen .block), [])],
    row 44 [off, (.record off (.record hole off)), off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 45 [off, (.record off (.record hole off)), off, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 46 [off, (.record off (.record hole off)), off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 47 [onBit, (.record off (.record hole off)), off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 48 [onBit, (.record off (.record hole off)), off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 49 [onBit, (.record off (.record hole off)), off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 50 [onBit, (.record off (.record hole off)), off, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 51 [onBit, (.record off (.record hole off)), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 52 [onBit, (.record onBit (.record (.unit true) onBit)), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 53 [onBit, (.record onBit (.record (.unit true) onBit)), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 54 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 55 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 56 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])],
    row 57 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 58 [off] []],
    [
    row 59 [onBit, onBit] []],
    [
    row 60 [] []],
    [
    row 61 [off] []],
    [
    row 62 [off, onBit] []],
    [
    row 63 [off, onBit] []],
    [
    row 64 [(.record off (.record hole off))] []]] := by rfl

theorem request_eq : request OgTextBuiltin.ifc OgTextBuiltin.own OgTextBuiltin.ph OgTextBuiltin.main_rows
    OgTextBuiltin.start OgTextBuiltin.result OgTextBuiltin.after := rfl

theorem verdict_type : validate11 OgTextBuiltin.g OgTextBuiltin.ifc OgTextBuiltin.own OgTextBuiltin.ph
    OgTextBuiltin.evidence 0 OgTextBuiltin.start OgTextBuiltin.main_rows OgTextBuiltin.result OgTextBuiltin.after = true :=
  OgTextBuiltin.verdict

end Core0.OgTextBuiltin.Contracts

namespace Core0.OgTextBuiltinBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTextBuiltinBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned intT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) []), 13),
    ((OgSpec.descriptor [] (.owned intT) []), 16),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 17),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 18)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 8)),
    (.declare 3 9),
    (.perform (.touch 1) 10),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 11)),
    (.perform (.last 1) 12),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 14),
    (.eval (.call 0 []) (.ignore 15)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTextBuiltinBad.evidence = [
    [
    row 1 [off, hole, off, off] [],
    row 2 [off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 13 [] [],
    row 14 [] [((.lOpen .block), [])],
    row 15 [] [((.lOpen .block), [])]],
    [
    row 16 [] []],
    [
    row 17 [off] []],
    [
    row 18 [off] []]] := by rfl

theorem request_eq : request OgTextBuiltinBad.ifc OgTextBuiltinBad.own OgTextBuiltinBad.ph OgTextBuiltinBad.main_rows
    OgTextBuiltinBad.start OgTextBuiltinBad.result OgTextBuiltinBad.after := rfl

theorem verdict_type : validate11 OgTextBuiltinBad.g OgTextBuiltinBad.ifc OgTextBuiltinBad.own OgTextBuiltinBad.ph
    OgTextBuiltinBad.evidence 0 OgTextBuiltinBad.start OgTextBuiltinBad.main_rows OgTextBuiltinBad.result OgTextBuiltinBad.after = false :=
  OgTextBuiltinBad.verdict

end Core0.OgTextBuiltinBad.Contracts

namespace Core0.OgTextCompare.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTextCompare.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, (.record intT intT))] (.owned intT) [intT]), 13),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 17),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, unitT, intT]), 21),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT), unitT, intT, intT, intT, intT]), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 65),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 66),
    ((OgSpec.descriptor [] (.owned intT) []), 67),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 68)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.declare 3 6),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 7)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 11 8)),
    (.openRegion .block 9),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 10)),
    (.fallTo 11),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 [.Fst]))])), (.takeExpr (.call 5 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 [.Snd]))]))]) (.store (.Owner (2, [])) 16)),
    (.eval (.atom (.move (2, []))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 2 19),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 20)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 22),
    (.declare 5 23),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 24)),
    (.declare 3 25),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 26)),
    (.openRegion (.iter 26 26) 27),
    (.eval (.call 7 [(.lend (.Via 0 []))]) (.test 28 35)),
    (.openRegion .block 29),
    (.eval (.call 5 [(.lend (.Via 1 [])), (.lend (.Via 2 []))]) (.test 30 33)),
    (.openRegion .block 31),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (3, [])) 32)),
    (.fallTo 33),
    (.fallTo 34)] ++
    [
    .continueLoop,
    (.fallTo 36),
    (.eval (.atom (.copyInt (.Owner (3, [])))) .give),
    (.openRegion .block 38),
    (.declare 6 39),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 40)),
    (.declare 0 41),
    (.eval (.call 8 []) (.store (.Owner (0, [.Fst])) 42)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 43)),
    (.declare 1 44),
    (.eval (.call 8 []) (.store (.Owner (1, [.Fst])) 45)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd])) 46)),
    (.perform (.watch 2 (0, [.Fst]) []) 47),
    (.declare 3 48),
    (.eval (.call 8 []) (.store (.Owner (3, [])) 49)),
    (.eval (.call 9 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 50)),
    (.declare 4 51)] ++
    [
    (.perform (.touch 2) 52),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst]))), (.lend (.Owner (6, [])))]) (.store (.Owner (4, [])) 53)),
    (.declare 5 54),
    (.perform (.touch 2) 55),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (0, [.Fst]))), (.lend (.Owner (6, [])))]) (.store (.Owner (5, [])) 56)),
    (.perform (.touch 2) 57),
    (.eval (.call 0 [(.lend (.Owner (0, [.Fst])))]) (.ignore 58)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 59)),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 60),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 61),
    (.perform (.last 2) 62),
    (.perform (.last 2) 63),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTextCompare.evidence = [
    [
    row 1 [off, off, off, off] [],
    row 2 [off, off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 6 [off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 7 [off, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 11 [off, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 8 [off, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 12 [off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 9 [off, onBit, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 10 [off, onBit, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 13 [(.record off off), (.record off off), off] [],
    row 14 [(.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 15 [(.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 16 [(.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 17 [off, off, off] [],
    row 18 [off, off, off] [((.lOpen .block), [])],
    row 19 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 20 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 21 [off, off, off, off, hole, off] [],
    row 22 [off, off, off, off, hole, off] [((.lOpen .block), [])],
    row 23 [off, off, off, off, hole, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 24 [off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 5)])],
    row 25 [off, off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 26 [off, off, off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 27 [off, off, off, onBit, hole, onBit] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 28 [off, off, off, onBit, hole, onBit] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 35 [off, off, off, onBit, hole, onBit] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 29 [off, off, off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]] ++
    [
    row 36 [off, off, off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 30 [off, off, off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 33 [off, off, off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 31 [off, off, off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 34 [off, off, off, onBit, hole, onBit] [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])],
    row 32 [off, off, off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5)])]],
    [
    row 37 [(.record off off), (.record off off), hole, off, off, off, off] [],
    row 38 [(.record off off), (.record off off), hole, off, off, off, off] [((.lOpen .block), [])],
    row 39 [(.record off off), (.record off off), hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 40 [(.record off off), (.record off off), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 6)])],
    row 41 [(.record off off), (.record off off), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])],
    row 42 [(.record onBit off), (.record off off), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])],
    row 43 [(.record onBit onBit), (.record off off), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])],
    row 44 [(.record onBit onBit), (.record off off), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 45 [(.record onBit onBit), (.record onBit off), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 46 [(.record onBit onBit), (.record onBit onBit), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]] ++
    [
    row 47 [(.record onBit onBit), (.record onBit onBit), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 48 [(.record onBit onBit), (.record onBit onBit), hole, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 49 [(.record onBit onBit), (.record onBit onBit), hole, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 50 [(.record onBit onBit), (.record onBit onBit), hole, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 51 [(.record onBit onBit), (.record onBit onBit), hole, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 52 [(.record onBit onBit), (.record onBit onBit), hole, onBit, off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 53 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 54 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 55 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 56 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), [])] ++
    [
    row 57 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 58 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 59 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 60 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 61 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(2, (.loan (.loc (0, [.Fst]))))], [(2, [])]), []),
    row 62 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 63 [(.record onBit onBit), (.record onBit onBit), hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]],
    [
    row 64 [off, off] []],
    [
    row 65 [onBit, onBit] []],
    [
    row 66 [off] []],
    [
    row 67 [] []],
    [
    row 68 [off, onBit] []]] := by rfl

theorem request_eq : request OgTextCompare.ifc OgTextCompare.own OgTextCompare.ph OgTextCompare.main_rows
    OgTextCompare.start OgTextCompare.result OgTextCompare.after := rfl

theorem verdict_type : validate11 OgTextCompare.g OgTextCompare.ifc OgTextCompare.own OgTextCompare.ph
    OgTextCompare.evidence 0 OgTextCompare.start OgTextCompare.main_rows OgTextCompare.result OgTextCompare.after = true :=
  OgTextCompare.verdict

end Core0.OgTextCompare.Contracts

namespace Core0.OgTextCompareBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTextCompareBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 16),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 17)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 8)),
    (.perform (.touch 1) 9),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.test 10 12)),
    (.openRegion .block 11),
    (.fallTo 12),
    (.perform (.last 1) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTextCompareBad.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 15 [] []],
    [
    row 16 [off] []],
    [
    row 17 [off, off] []]] := by rfl

theorem request_eq : request OgTextCompareBad.ifc OgTextCompareBad.own OgTextCompareBad.ph OgTextCompareBad.main_rows
    OgTextCompareBad.start OgTextCompareBad.result OgTextCompareBad.after := rfl

theorem verdict_type : validate11 OgTextCompareBad.g OgTextCompareBad.ifc OgTextCompareBad.own OgTextCompareBad.ph
    OgTextCompareBad.evidence 0 OgTextCompareBad.start OgTextCompareBad.main_rows OgTextCompareBad.result OgTextCompareBad.after = false :=
  OgTextCompareBad.verdict

end Core0.OgTextCompareBad.Contracts
