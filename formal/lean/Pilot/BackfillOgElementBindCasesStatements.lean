import Pilot.BackfillOgElementBindCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgElementBind.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementBind.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) [intT, intT, intT, (.record intT intT), intT]), 1),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) [intT, intT, intT, (.record intT intT)]), 24),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT intT) intT)))]), 40),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 62),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 63),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 65),
    ((OgSpec.descriptor [] (.owned intT) []), 66),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT intT) intT))))] (.owned unitT) []), 67),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 68)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 8)),
    (.declare 5 9),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (5, [])))]) (.test 12 22)),
    (.openRegion .block 13),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 14 19)),
    (.openRegion .block 15),
    (.declare 4 16),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 17))] ++
    [
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (2, [])) 18)),
    (.fallTo 19),
    (.fallTo 20),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 21)),
    .continueLoop,
    (.fallTo 23),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 25),
    (.declare 1 26),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 27)),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 29)),
    (.declare 3 30),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 31)),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 32 37)),
    (.openRegion .block 33),
    (.declare 4 34)] ++
    [
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 35)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Snd])))]) (.store (.Owner (2, [])) 36)),
    (.fallTo 39),
    (.openRegion .block 38),
    (.fallTo 39),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 43)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (3 : Int)) (.int (1 : Int))) (.int (0 : Int))))))]) (.ignore 44)),
    (.declare 1 45),
    (.eval (.call 7 []) (.store (.Owner (1, [])) 46)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 47)),
    (.declare 5 48),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))))))) (.store (.Owner (5, [])) 49)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (5, [.Snd, .Fst, .Fst, .Fst])) 50)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (5, [.Snd, .Fst, .Fst, .Snd])) 51))] ++
    [
    (.eval (.atom (.move (1, []))) (.store (.Owner (5, [.Snd, .Fst, .Snd])) 52)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 53)),
    (.declare 2 54),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [])) 55)),
    (.declare 3 56),
    (.eval (.call 7 []) (.store (.Owner (3, [])) 57)),
    (.declare 4 58),
    (.eval (.call 0 [(.takeMove (3, []))]) (.store (.Owner (4, [])) 59)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 60),
    (.eval (.call 1 [(.takeMove (2, []))]) (.ignore 61)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementBind.evidence = [
    [
    row 1 [onBit, off, off, off, (.record off off), off] [],
    row 2 [onBit, off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [onBit, off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 6 [off, onBit, onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 7 [off, onBit, onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 8 [off, onBit, onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 9 [off, onBit, onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 10 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 11 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 12 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 22 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 13 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 23 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 14 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 19 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 15 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 20 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 16 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 21 [off, onBit, onBit, onBit, (.record off off), onBit] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 17 [off, onBit, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 18 [off, onBit, onBit, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 24 [onBit, off, off, off, (.record off off)] [],
    row 25 [onBit, off, off, off, (.record off off)] [((.lOpen .block), [])],
    row 26 [onBit, off, off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 27 [off, onBit, off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 28 [off, onBit, off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 29 [off, onBit, onBit, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 30 [off, onBit, onBit, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 31 [off, onBit, onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 32 [off, onBit, onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 37 [off, onBit, onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 33 [off, onBit, onBit, onBit, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 38 [off, onBit, onBit, onBit, (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 34 [off, onBit, onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 39 [off, onBit, onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 35 [off, onBit, onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 36 [off, onBit, onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 40 [off, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [],
    row 41 [off, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [])],
    row 42 [off, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [onBit, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 44 [onBit, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 45 [onBit, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, onBit, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 47 [onBit, onBit, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, off, off, off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit onBit) onBit)))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 50 [onBit, onBit, off, off, off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit onBit) onBit)))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, off, off, off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit onBit) onBit)))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, off, off, off, off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit onBit) onBit)))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, off, off, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [off, off, onBit, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [off, off, onBit, off, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [off, off, onBit, onBit, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [off, off, onBit, onBit, off, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [off, off, onBit, off, onBit, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 60 [off, off, onBit, off, onBit, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [off, off, off, off, onBit, (.record off (.record (.record (.record off off) off) (.record (.record off off) off)))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 62 [off] []],
    [
    row 63 [off] []],
    [
    row 64 [off, off] []],
    [
    row 65 [off, onBit] []],
    [
    row 66 [] []],
    [
    row 67 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit onBit) onBit)))] []],
    [
    row 68 [off, onBit] []]] := by rfl

theorem request_eq : request OgElementBind.ifc OgElementBind.own OgElementBind.ph OgElementBind.main_rows
    OgElementBind.start OgElementBind.result OgElementBind.after := rfl

theorem verdict_type : validate11 OgElementBind.g OgElementBind.ifc OgElementBind.own OgElementBind.ph
    OgElementBind.evidence 0 OgElementBind.start OgElementBind.main_rows OgElementBind.result OgElementBind.after = true :=
  OgElementBind.verdict

end Core0.OgElementBind.Contracts

namespace Core0.OgElementBindBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementBindBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) [intT, intT, intT, (.record intT intT), intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 16),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 23),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record (.record intT intT) intT) (.record intT intT))))] (.owned unitT) []), 27)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 8)),
    (.eval (.call 2 [(.lend (.Owner (1, [])))]) (.test 9 15)),
    (.openRegion .block 10),
    (.declare 4 11),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 12)),
    (.declare 5 13),
    (.eval (.call 5 [(.lend (.Owner (4, [.Fst]))), (.takeExpr (.call 4 [(.takeExpr (.call 2 [(.lend (.Owner (2, [])))]))]))]) (.store (.Owner (5, [])) 14)),
    (.eval (.atom (.move (5, []))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 17)] ++
    [
    (.declare 0 18),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 19)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.int (3 : Int)) (.int (1 : Int))))))]) (.ignore 20)),
    (.eval (.call 0 [(.takeMove (0, []))]) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementBindBad.evidence = [
    [
    row 1 [onBit, off, off, off, (.record off off), off] [],
    row 2 [onBit, off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [onBit, off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 6 [off, off, onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 7 [off, off, onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 8 [off, off, onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 16 [off] [],
    row 17 [off] [((.lOpen .block), [])],
    row 18 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [off] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 22 [off] []],
    [
    row 23 [off] []],
    [
    row 24 [onBit] []],
    [
    row 25 [off, onBit] []],
    [
    row 26 [] []],
    [
    row 27 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record onBit onBit)))] []]] := by rfl

theorem request_eq : request OgElementBindBad.ifc OgElementBindBad.own OgElementBindBad.ph OgElementBindBad.main_rows
    OgElementBindBad.start OgElementBindBad.result OgElementBindBad.after := rfl

theorem verdict_type : validate11 OgElementBindBad.g OgElementBindBad.ifc OgElementBindBad.own OgElementBindBad.ph
    OgElementBindBad.evidence 0 OgElementBindBad.start OgElementBindBad.main_rows OgElementBindBad.result OgElementBindBad.after = false :=
  OgElementBindBad.verdict

end Core0.OgElementBindBad.Contracts

namespace Core0.OgElementBuiltin.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementBuiltin.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [(.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT (.record unitT intT)), unitT, (.record intT (.record unitT intT)), (.record intT (.record unitT intT)), intT]), 5),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record unitT intT)))] (.owned (.record intT (.record unitT intT))) []), 33),
    ((OgSpec.descriptor [] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record unitT intT)))] (.owned unitT) []), 35),
    ((OgSpec.descriptor [(.byMut, intT), (.byMut, intT)] (.owned unitT) []), 36),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 37)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.takeLiteral (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 8)),
    (.declare 4 9),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (4, [])) 10)),
    (.eval (.call 3 []) (.store (.Owner (4, [.Snd, .Snd])) 11)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 12)),
    (.declare 1 13),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 14)),
    (.declare 5 15),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (5, [])) 16)),
    (.eval (.call 3 []) (.store (.Owner (5, [.Snd, .Snd])) 17))] ++
    [
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeMove (5, []))]) (.ignore 18)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 19)),
    (.declare 2 20),
    (.declare 6 21),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 22)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 23)),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.test 24 30)),
    (.openRegion .block 25),
    (.perform (.watch 4 (2, [.Snd, .Snd]) []) 26),
    (.perform (.touch 4) 27),
    (.perform (.last 4) 28),
    (.perform (.last 4) 29),
    (.fallTo 30),
    (.perform (.last 4) 31),
    (.perform (.last 4) 32),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementBuiltin.evidence = [
    [
    row 1 [off, off, (.record off (.record hole off))] [],
    row 2 [off, off, (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [off, off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [off, off, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [],
    row 6 [off, off, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [])],
    row 7 [off, off, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [onBit, off, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [onBit, off, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 10 [onBit, off, (.record off (.record hole off)), hole, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 11 [onBit, off, (.record off (.record hole off)), hole, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 12 [onBit, off, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 13 [onBit, off, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 14 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]] ++
    [
    row 15 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 16 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 17 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 18 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 19 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 20 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 21 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 22 [onBit, onBit, (.record off (.record hole off)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 23 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 24 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]] ++
    [
    row 30 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 25 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 31 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 26 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])] (([(4, (.loan (.loc (2, [.Snd, .Snd]))))], [(4, [])]), []),
    row 32 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 27 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])] (([(4, (.loan (.loc (2, [.Snd, .Snd]))))], [(4, [])]), []),
    row 28 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 29 [onBit, onBit, (.record onBit (.record (.unit true) onBit)), hole, (.record off (.record hole off)), (.record off (.record hole off)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]],
    [
    row 33 [off, (.record onBit (.record (.unit true) onBit))] []],
    [
    row 34 [] []],
    [
    row 35 [off, (.record onBit (.record (.unit true) onBit))] []],
    [
    row 36 [off, off] []],
    [
    row 37 [(.record off (.record hole off))] []]] := by rfl

theorem request_eq : request OgElementBuiltin.ifc OgElementBuiltin.own OgElementBuiltin.ph OgElementBuiltin.main_rows
    OgElementBuiltin.start OgElementBuiltin.result OgElementBuiltin.after := rfl

theorem verdict_type : validate11 OgElementBuiltin.g OgElementBuiltin.ifc OgElementBuiltin.own OgElementBuiltin.ph
    OgElementBuiltin.evidence 0 OgElementBuiltin.start OgElementBuiltin.main_rows OgElementBuiltin.result OgElementBuiltin.after = true :=
  OgElementBuiltin.verdict

end Core0.OgElementBuiltin.Contracts

namespace Core0.OgElementBuiltinBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementBuiltinBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT, (.record intT (.record unitT intT)), (.record intT (.record unitT intT)), (.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 33),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record unitT intT)))] (.owned unitT) []), 34),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record unitT intT)))] (.owned (.record intT (.record unitT intT))) []), 36),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 38)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (4, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.declare 5 7),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (5, [])) 8)),
    (.eval (.call 1 []) (.store (.Owner (5, [.Snd, .Snd])) 9)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 10)),
    (.declare 1 11),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 12)),
    (.perform (.watch 4 (0, []) []) 13),
    (.openRegion (.iter 13 13) 14),
    (.perform (.touch 4) 15),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 16 29)),
    (.openRegion .block 17)] ++
    [
    (.declare 3 18),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))]) (.store (.Owner (3, [])) 19)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 20 23)),
    (.openRegion .block 21),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 22)),
    (.fallTo 23),
    (.eval (.call 5 [(.lend (.Owner (3, [])))]) (.test 24 27)),
    (.openRegion .block 25),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (1, [])) 26)),
    (.fallTo 27),
    (.fallTo 28),
    .continueLoop,
    (.perform (.last 4) 30),
    (.fallTo 31),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 32),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementBuiltinBad.evidence = [
    [
    row 1 [off, off, hole, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [],
    row 2 [off, off, hole, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [off, off, hole, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [off, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [off, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 6 [onBit, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 7 [onBit, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 8 [onBit, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 9 [onBit, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 10 [onBit, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]] ++
    [
    row 11 [onBit, off, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 12 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 13 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 14 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 15 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 16 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 29 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 17 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), []),
    row 30 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 18 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])] (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])] ++
    [
    row 31 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])],
    row 32 [onBit, onBit, hole, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0), (.retireLocal 4)])]],
    [
    row 33 [] []],
    [
    row 34 [off, (.record onBit (.record (.unit true) onBit))] []],
    [
    row 35 [off] []],
    [
    row 36 [off, (.record onBit (.record (.unit true) onBit))] []],
    [
    row 37 [(.record off (.record hole off))] []],
    [
    row 38 [off, onBit] []]] := by rfl

theorem request_eq : request OgElementBuiltinBad.ifc OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.main_rows
    OgElementBuiltinBad.start OgElementBuiltinBad.result OgElementBuiltinBad.after := rfl

theorem verdict_type : validate11 OgElementBuiltinBad.g OgElementBuiltinBad.ifc OgElementBuiltinBad.own OgElementBuiltinBad.ph
    OgElementBuiltinBad.evidence 0 OgElementBuiltinBad.start OgElementBuiltinBad.main_rows OgElementBuiltinBad.result OgElementBuiltinBad.after = false :=
  OgElementBuiltinBad.verdict

end Core0.OgElementBuiltinBad.Contracts

namespace Core0.OgElementLend.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementLend.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byMut, intT)] (.owned unitT) [(.record intT intT), intT, intT]), 7),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT intT))))] (.owned intT) [intT, unitT, intT, intT, (.record intT intT), intT, intT]), 23),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, (.record intT (.record intT (.record intT intT))), intT, (.record intT intT), intT]), 49),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 76),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 77),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 78),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 79),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT intT))))] (.owned intT) []), 80),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 81),
    ((OgSpec.descriptor [] (.owned intT) []), 82),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 83)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 10)),
    (.eval (.call 6 [(.lend (.Via 1 [])), (.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.test 11 22)),
    (.openRegion .block 12),
    (.declare 4 13),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [])) 14)),
    (.eval (.call 7 [(.lend (.Via 2 [])), (.takeExpr (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]))]) (.ignore 15)),
    (.declare 5 16),
    (.borrow .Shared (.Via 0 []) 17)] ++
    [
    (.eval (.call 6 [(.lend (.Via 2 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [])) 18)),
    (.eval (.call 1 [(.lend (.Via 1 [])), (.lend (.Owner (5, []))), (.lend (.Via 3 []))]) (.ignore 19)),
    (.endChild 20),
    (.fallTo 21),
    (.fallTo 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 24),
    (.declare 4 25),
    (.eval (.call 8 [(.lend (.Via 0 []))]) (.test 26 31)),
    (.openRegion .block 27),
    (.declare 1 28),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 30)),
    (.fallTo 48),
    (.openRegion .block 32),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Fst]))]) (.test 33 35)),
    (.openRegion .block 34)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.declare 3 36),
    (.declare 7 37),
    (.declare 5 38),
    (.declare 6 39),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (6, [])) 40)),
    (.borrow .Shared (.Via 0 [.Snd, .Snd, .Fst]) 41),
    (.eval (.call 9 [(.lend (.Via 1 [.Snd, .Snd, .Fst]))]) (.store (.Owner (5, [])) 42)),
    (.eval (.call 0 [(.lend (.Owner (5, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 43)),
    (.endChild 44),
    (.fallTo 45),
    (.eval (.atom (.move (7, []))) (.store (.Owner (3, [])) 46)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 47)),
    (.fallTo 48),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 50),
    (.declare 0 51)] ++
    [
    (.eval (.call 10 []) (.store (.Owner (0, [])) 52)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int))))]) (.ignore 53)),
    (.eval (.call 11 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (3 : Int)) (.int (4 : Int))))]) (.ignore 54)),
    (.declare 1 55),
    (.eval (.call 10 []) (.store (.Owner (1, [])) 56)),
    (.declare 4 57),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 58)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (4, []))), (.lend (.Owner (1, [])))]) (.ignore 59)),
    (.declare 2 60),
    (.declare 6 61),
    (.declare 5 62),
    (.borrow .Shared (.Owner (0, [])) 63),
    (.eval (.call 9 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 64)),
    (.eval (.call 0 [(.lend (.Owner (5, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 65)),
    (.endChild 66),
    (.fallTo 67),
    (.eval (.atom (.move (6, []))) (.store (.Owner (2, [])) 68))] ++
    [
    (.declare 3 69),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (3, [])) 70)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (3, [.Snd, .Snd, .Fst])) 71)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [.Snd, .Snd, .Snd])) 72)),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.ignore 73)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 74),
    (.eval (.call 2 [(.lend (.Owner (3, [])))]) (.ignore 75)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementLend.evidence = [
    [
    row 1 [(.record off off), off, off, off] [],
    row 2 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 5 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 7 [off, off, off, (.record off off), off, off] [],
    row 8 [off, off, off, (.record off off), off, off] [((.lOpen .block), [])],
    row 9 [off, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 10 [off, off, off, (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 11 [off, off, off, (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 22 [off, off, off, (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [off, off, off, (.record onBit onBit), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 13 [off, off, off, (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 14 [off, off, off, (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 15 [off, off, off, (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]] ++
    [
    row 16 [off, off, off, (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 17 [off, off, off, (.record onBit onBit), onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 18 [off, off, off, (.record onBit onBit), onBit, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 19 [off, off, off, (.record onBit onBit), onBit, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 20 [off, off, off, (.record onBit onBit), onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])],
    row 21 [off, off, off, (.record onBit onBit), onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 23 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [],
    row 24 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [])],
    row 25 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 26 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 31 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 27 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 32 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 28 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 33 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 35 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 29 [(.record off (.record off (.record off off))), onBit, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 34 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 36 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 30 [(.record off (.record off (.record off off))), onBit, hole, off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 37 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 48 [(.record off (.record off (.record off off))), off, hole, off, onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 38 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 39 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 40 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 41 [(.record off (.record off (.record off off))), off, hole, off, off, (.record off off), onBit, off] [((.lChild .Shared (.param 0 [.Snd, .Snd, .Fst]) (.mk [] (.param 0 [.Snd, .Snd, .Fst])) [(.Shared, (.param 0 [.Snd, .Snd, .Fst]))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 42 [(.record off (.record off (.record off off))), off, hole, off, off, (.record onBit onBit), onBit, off] [((.lChild .Shared (.param 0 [.Snd, .Snd, .Fst]) (.mk [] (.param 0 [.Snd, .Snd, .Fst])) [(.Shared, (.param 0 [.Snd, .Snd, .Fst]))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 43 [(.record off (.record off (.record off off))), off, hole, off, off, (.record onBit onBit), onBit, onBit] [((.lChild .Shared (.param 0 [.Snd, .Snd, .Fst]) (.mk [] (.param 0 [.Snd, .Snd, .Fst])) [(.Shared, (.param 0 [.Snd, .Snd, .Fst]))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 44 [(.record off (.record off (.record off off))), off, hole, off, off, (.record onBit onBit), onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 45 [(.record off (.record off (.record off off))), off, hole, off, off, (.record onBit onBit), onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 46 [(.record off (.record off (.record off off))), off, hole, onBit, off, (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 47 [(.record off (.record off (.record off off))), off, hole, onBit, onBit, (.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 4)])]],
    [
    row 49 [off, off, off, (.record off (.record off (.record off off))), off, (.record off off), off] [],
    row 50 [off, off, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [])],
    row 51 [off, off, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 52 [onBit, off, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 53 [onBit, off, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 54 [onBit, off, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 55 [onBit, off, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, onBit, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 57 [onBit, onBit, off, (.record off (.record off (.record off off))), off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 59 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record off off), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record onBit onBit), off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record onBit onBit), onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record onBit onBit), onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [onBit, onBit, off, (.record off (.record off (.record off off))), onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [onBit, onBit, onBit, (.record off (.record off (.record off off))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 69 [onBit, onBit, onBit, (.record off (.record off (.record off off))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [onBit, onBit, onBit, (.record onBit (.record onBit (.record onBit onBit))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 71 [off, onBit, onBit, (.record onBit (.record onBit (.record onBit onBit))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 72 [off, onBit, onBit, (.record onBit (.record onBit (.record onBit onBit))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 73 [off, onBit, onBit, (.record onBit (.record onBit (.record onBit onBit))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 74 [off, onBit, onBit, (.record onBit (.record onBit (.record onBit onBit))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [off, onBit, onBit, (.record onBit (.record onBit (.record onBit onBit))), onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 6), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 76 [off, off] []],
    [
    row 77 [off] []],
    [
    row 78 [off, onBit] []],
    [
    row 79 [off, onBit] []],
    [
    row 80 [(.record off (.record off (.record off off)))] []],
    [
    row 81 [off] []],
    [
    row 82 [] []],
    [
    row 83 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgElementLend.ifc OgElementLend.own OgElementLend.ph OgElementLend.main_rows
    OgElementLend.start OgElementLend.result OgElementLend.after := rfl

theorem verdict_type : validate11 OgElementLend.g OgElementLend.ifc OgElementLend.own OgElementLend.ph
    OgElementLend.evidence 0 OgElementLend.start OgElementLend.main_rows OgElementLend.result OgElementLend.after = true :=
  OgElementLend.verdict

end Core0.OgElementLend.Contracts

namespace Core0.OgElementLendBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementLendBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, (.record intT intT), intT, intT]), 7),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 31)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 2 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int))))]) (.ignore 11)),
    (.declare 1 12),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 13)),
    (.declare 2 14),
    (.declare 5 15),
    (.declare 3 16),
    (.declare 4 17)] ++
    [
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [])) 18)),
    (.borrow .Shared (.Owner (0, [])) 19),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 20)),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 21)),
    (.endChild 22),
    (.fallTo 23),
    (.eval (.atom (.move (5, []))) (.store (.Owner (2, [])) 24)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 25),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementLendBad.evidence = [
    [
    row 1 [(.record off off), off, off, off] [],
    row 2 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 5 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 7 [off, off, off, (.record off off), off, off] [],
    row 8 [off, off, off, (.record off off), off, off] [((.lOpen .block), [])],
    row 9 [off, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [onBit, off, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [off, onBit, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [off, onBit, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 15 [off, onBit, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 16 [off, onBit, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 17 [off, onBit, off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 18 [off, onBit, off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 27 [off, off] []],
    [
    row 28 [] []],
    [
    row 29 [off, (.record onBit onBit)] []],
    [
    row 30 [off] []],
    [
    row 31 [off] []]] := by rfl

theorem request_eq : request OgElementLendBad.ifc OgElementLendBad.own OgElementLendBad.ph OgElementLendBad.main_rows
    OgElementLendBad.start OgElementLendBad.result OgElementLendBad.after := rfl

theorem verdict_type : validate11 OgElementLendBad.g OgElementLendBad.ifc OgElementLendBad.own OgElementLendBad.ph
    OgElementLendBad.evidence 0 OgElementLendBad.start OgElementLendBad.main_rows OgElementLendBad.result OgElementLendBad.after = false :=
  OgElementLendBad.verdict

end Core0.OgElementLendBad.Contracts
