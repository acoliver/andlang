import Pilot.BackfillOgBuiltinTempCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgBuiltinTemp.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltinTemp.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, (.record intT intT))] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT, intT]), 9),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT)]), 38),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 48),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT, intT, intT]), 53),
    ((OgSpec.descriptor [] (.owned intT) []), 86),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 87),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 88),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 89),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 90),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 91),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 92)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 4)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.test 5 8)),
    (.openRegion .block 6),
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.fallTo 8),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 3 11),
    (.eval (.call 0 [(.lend (.Via 1 [.Snd]))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (3, [])))]) (.ignore 13)),
    (.declare 4 14),
    (.perform (.inspect (.copyInt (.Via 1 [.Fst]))) 15),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 16)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (4, [])))]) (.ignore 17))] ++
    [
    (.declare 5 18),
    (.eval (.atom (.lit (.int (120 : Int)))) (.store (.Owner (5, [])) 19)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (5, [])))]) (.ignore 20)),
    (.declare 2 21),
    (.declare 8 22),
    (.declare 6 23),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 24)),
    (.declare 7 25),
    (.borrow .Shared (.Via 0 []) 26),
    (.eval (.call 0 [(.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 27)),
    (.eval (.call 9 [(.lend (.Via 1 [])), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 28)),
    (.endChild 29),
    (.fallTo 30),
    (.eval (.atom (.move (8, []))) (.store (.Owner (2, [])) 31)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 32 37)),
    (.openRegion .block 33),
    (.declare 9 34)] ++
    [
    (.eval (.atom (.lit (.int (121 : Int)))) (.store (.Owner (9, [])) 35)),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.lend (.Owner (9, [])))]) (.ignore 36)),
    (.fallTo 37),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 39),
    (.eval (.call 4 []) (.ignore 40)),
    (.declare 0 41),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 42)),
    (.declare 1 43),
    (.eval (.call 5 []) (.store (.Owner (1, [.Fst])) 44)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Snd])) 45)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 46)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 47),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 49),
    (.declare 1 50),
    (.eval (.call 10 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 51))] ++
    [
    (.eval (.call 7 [(.lend (.Owner (1, [])))]) (.ignore 52)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 56)),
    (.declare 1 57),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 58)),
    (.eval (.call 11 [(.lend (.Owner (1, []))), (.takeExpr (.call 5 []))]) (.ignore 59)),
    (.declare 2 60),
    (.declare 5 61),
    (.declare 4 62),
    (.borrow .Shared (.Owner (0, [])) 63),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 64)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 65)),
    (.endChild 66),
    (.fallTo 67),
    (.eval (.atom (.move (5, []))) (.store (.Owner (2, [])) 68))] ++
    [
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 69 74)),
    (.openRegion .block 70),
    (.declare 6 71),
    (.eval (.atom (.lit (.int (122 : Int)))) (.store (.Owner (6, [])) 72)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.ignore 73)),
    (.fallTo 74),
    (.declare 3 75),
    (.declare 8 76),
    (.declare 7 77),
    (.borrow .Shared (.Owner (1, [])) 78),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 79)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 80)),
    (.endChild 81),
    (.fallTo 82),
    (.eval (.atom (.move (8, []))) (.store (.Owner (3, [])) 83)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 84),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 85)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltinTemp.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 9 [off, (.record off off), off, off, off, off, off, off, off, off] [],
    row 10 [off, (.record off off), off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 11 [off, (.record off off), off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [off, (.record off off), off, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 13 [off, (.record off off), off, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 14 [off, (.record off off), off, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 15 [off, (.record off off), off, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 16 [off, (.record off off), off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 17 [off, (.record off off), off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 18 [off, (.record off off), off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]] ++
    [
    row 19 [off, (.record off off), off, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 20 [off, (.record off off), off, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 21 [off, (.record off off), off, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 22 [off, (.record off off), off, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 23 [off, (.record off off), off, onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 24 [off, (.record off off), off, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 25 [off, (.record off off), off, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 26 [off, (.record off off), off, onBit, onBit, onBit, onBit, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 27 [off, (.record off off), off, onBit, onBit, onBit, onBit, onBit, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 28 [off, (.record off off), off, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]] ++
    [
    row 29 [off, (.record off off), off, onBit, onBit, onBit, onBit, onBit, onBit, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 30 [off, (.record off off), off, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 31 [off, (.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 32 [off, (.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 37 [off, (.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 33 [off, (.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 34 [off, (.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 35 [off, (.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])],
    row 36 [off, (.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 9)]), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 8), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3)])]],
    [
    row 38 [off, (.record off off)] [],
    row 39 [off, (.record off off)] [((.lOpen .block), [])],
    row 40 [off, (.record off off)] [((.lOpen .block), [])],
    row 41 [off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 42 [onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, (.record onBit off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 47 [onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 48 [off, off] [],
    row 49 [off, off] [((.lOpen .block), [])],
    row 50 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 51 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 52 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 53 [off, off, off, off, off, off, off, off, off] [],
    row 54 [off, off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 55 [off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 57 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 63 [onBit, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, off, off, onBit, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, off, off, onBit, onBit, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, off, off, onBit, onBit, off, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [onBit, onBit, off, off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 74 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 71 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 76 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 72 [onBit, onBit, onBit, off, onBit, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 77 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 73 [onBit, onBit, onBit, off, onBit, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 78 [onBit, onBit, onBit, off, onBit, off, off, off, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 79 [onBit, onBit, onBit, off, onBit, off, off, onBit, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 80 [onBit, onBit, onBit, off, onBit, off, off, onBit, onBit] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 81 [onBit, onBit, onBit, off, onBit, off, off, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 82 [onBit, onBit, onBit, off, onBit, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 83 [onBit, onBit, onBit, onBit, onBit, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 84 [onBit, onBit, onBit, onBit, onBit, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 85 [onBit, onBit, onBit, onBit, onBit, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 8), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 86 [] []],
    [
    row 87 [off, onBit] []],
    [
    row 88 [off] []],
    [
    row 89 [off, off] []],
    [
    row 90 [off, off] []],
    [
    row 91 [off] []],
    [
    row 92 [off, onBit] []]] := by rfl

theorem request_eq : request OgBuiltinTemp.ifc OgBuiltinTemp.own OgBuiltinTemp.ph OgBuiltinTemp.main_rows
    OgBuiltinTemp.start OgBuiltinTemp.result OgBuiltinTemp.after := rfl

theorem verdict_type : validate11 OgBuiltinTemp.g OgBuiltinTemp.ifc OgBuiltinTemp.own OgBuiltinTemp.ph
    OgBuiltinTemp.evidence 0 OgBuiltinTemp.start OgBuiltinTemp.main_rows OgBuiltinTemp.result OgBuiltinTemp.after = true :=
  OgBuiltinTemp.verdict

end Core0.OgBuiltinTemp.Contracts

namespace Core0.OgBuiltinTempBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgBuiltinTempBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT, intT, (.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT]), 15),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT (.record unitT intT))) []), 32),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 33),
    ((OgSpec.descriptor [] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 36)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 3 [(.lend (.Owner (3, [])))]) (.test 6 11)),
    (.openRegion .block 7),
    (.declare 1 8),
    (.eval (.atom (.move (3, [.Snd, .Snd]))) (.store (.Owner (1, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 10)),
    (.fallTo 14),
    (.openRegion .block 12),
    (.eval (.call 4 []) (.store (.Owner (2, [])) 13)),
    (.fallTo 14),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.declare 0 17)] ++
    [
    (.eval (.call 4 []) (.store (.Owner (0, [])) 18)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeExpr (.call 4 []))]) (.ignore 19)),
    (.declare 1 20),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 21)),
    (.declare 2 22),
    (.declare 4 23),
    (.declare 3 24),
    (.borrow .Shared (.Owner (0, [])) 25),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 26)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 27)),
    (.endChild 28),
    (.fallTo 29),
    (.eval (.atom (.move (4, []))) (.store (.Owner (2, [])) 30)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 31),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgBuiltinTempBad.evidence = [
    [
    row 1 [off, off, off, (.record off (.record hole off))] [],
    row 2 [off, off, off, (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [off, off, off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, off, off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 5 [off, off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [off, off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 11 [off, off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 7 [off, off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 12 [off, off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 8 [off, off, off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 13 [off, off, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 9 [off, onBit, off, (.record onBit (.record (.unit true) off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 14 [off, off, onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 10 [off, off, onBit, (.record onBit (.record (.unit true) off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 14 [off, off, onBit, (.record onBit (.record (.unit true) off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 15 [off, off, off, off, off] [],
    row 16 [off, off, off, off, off] [((.lOpen .block), [])],
    row 17 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 21 [onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 23 [onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 24 [onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 25 [onBit, onBit, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 32 [off] []],
    [
    row 33 [(.record off (.record hole off))] []],
    [
    row 34 [] []],
    [
    row 35 [off, onBit] []],
    [
    row 36 [off, off] []]] := by rfl

theorem request_eq : request OgBuiltinTempBad.ifc OgBuiltinTempBad.own OgBuiltinTempBad.ph OgBuiltinTempBad.main_rows
    OgBuiltinTempBad.start OgBuiltinTempBad.result OgBuiltinTempBad.after := rfl

theorem verdict_type : validate11 OgBuiltinTempBad.g OgBuiltinTempBad.ifc OgBuiltinTempBad.own OgBuiltinTempBad.ph
    OgBuiltinTempBad.evidence 0 OgBuiltinTempBad.start OgBuiltinTempBad.main_rows OgBuiltinTempBad.result OgBuiltinTempBad.after = false :=
  OgBuiltinTempBad.verdict

end Core0.OgBuiltinTempBad.Contracts

namespace Core0.OgCallView.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCallView.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT))), (.byBorrow, intT)] (.view .Shared (.record intT intT) (.default false)) []), 5),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.owned intT) [intT, intT, intT, (.record intT intT)]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), (.record (.record intT intT) (.record intT intT)), intT, intT, (.record intT intT), (.record intT intT), intT]), 25),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 54),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 55),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 56),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 57),
    ((OgSpec.descriptor [] (.owned intT) []), 58),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 59),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.owned intT) []), 60)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.returnView 0 [.Fst]),
    (.openRegion .block 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 10)),
    (.declare 1 11),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 14)),
    (.openRegion (.iter 14 14) 15),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 4 [(.lend (.Via 0 [.Snd, .Fst]))]))]) (.test 16 23)),
    (.openRegion .block 17)] ++
    [
    (.declare 3 18),
    (.eval (.atom (.copyInt (.Owner (4, [.Fst])))) (.store (.Owner (3, [])) 19)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 20)),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 21)),
    (.fallTo 22),
    .continueLoop,
    (.fallTo 24),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 28)),
    (.declare 5 29),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (5, [])) 30)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [.Fst])) 31)),
    (.eval (.call 8 []) (.store (.Owner (5, [.Snd])) 32)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 33)),
    (.declare 6 34)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 35)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (6, [.Fst])) 36)),
    (.eval (.call 8 []) (.store (.Owner (6, [.Snd])) 37)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 38)),
    (.declare 1 39),
    (.eval (.atom (.lit (.int (7 : Int)))) (.store (.Owner (1, [.Fst])) 40)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Snd])) 41)),
    (.declare 2 42),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 43)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Snd, .Fst])) 44)),
    (.eval (.call 8 []) (.store (.Owner (2, [.Snd, .Snd])) 45)),
    (.declare 3 46),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 47)),
    (.declare 4 48),
    (.declare 7 49),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (7, [])) 50)),
    (.eval (.call 10 [(.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 51))] ++
    [
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 52),
    (.eval (.call 2 [(.lend (.Owner (2, [])))]) (.ignore 53)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCallView.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record (.record off off) (.record off off)), off] [],
    row 6 [(.record (.record off off) (.record off off)), off] [((.lOpen .block), [])]],
    [
    row 7 [(.record (.record off off) (.record off off)), off, off, off, (.record off off)] [],
    row 8 [(.record (.record off off) (.record off off)), off, off, off, (.record off off)] [((.lOpen .block), [])],
    row 9 [(.record (.record off off) (.record off off)), off, off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 10 [(.record (.record off off) (.record off off)), off, off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)])],
    row 11 [(.record (.record off off) (.record off off)), off, off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 12 [(.record (.record off off) (.record off off)), onBit, off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 13 [(.record (.record off off) (.record off off)), onBit, off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 14 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 15 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 16 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 23 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 17 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 24 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 18 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 19 [(.record (.record off off) (.record off off)), onBit, onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 20 [(.record (.record off off) (.record off off)), onBit, onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 21 [(.record (.record off off) (.record off off)), onBit, onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 22 [(.record (.record off off) (.record off off)), onBit, onBit, off, (.record onBit onBit)] [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 25 [off, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [],
    row 26 [off, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 27 [off, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 30 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 31 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 32 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 33 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 34 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]] ++
    [
    row 35 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 36 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 37 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 38 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 39 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 40 [onBit, (.record onBit off), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 41 [onBit, (.record onBit onBit), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 42 [onBit, (.record onBit onBit), (.record (.record off off) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 43 [onBit, (.record off off), (.record (.record onBit onBit) (.record off off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 44 [off, (.record off off), (.record (.record onBit onBit) (.record onBit off)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]] ++
    [
    row 45 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 46 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 47 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), onBit, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 48 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), onBit, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 49 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), onBit, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 50 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), onBit, off, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 51 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), onBit, onBit, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 52 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), onBit, onBit, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])],
    row 53 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), onBit, onBit, (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]],
    [
    row 54 [off] []],
    [
    row 55 [onBit] []],
    [
    row 56 [off, onBit] []],
    [
    row 57 [off, off] []],
    [
    row 58 [] []],
    [
    row 59 [off, (.record onBit onBit)] []],
    [
    row 60 [(.record (.record off off) (.record off off))] []]] := by rfl

theorem request_eq : request OgCallView.ifc OgCallView.own OgCallView.ph OgCallView.main_rows
    OgCallView.start OgCallView.result OgCallView.after := rfl

theorem verdict_type : validate11 OgCallView.g OgCallView.ifc OgCallView.own OgCallView.ph
    OgCallView.evidence 0 OgCallView.start OgCallView.main_rows OgCallView.result OgCallView.after = true :=
  OgCallView.verdict

end Core0.OgCallView.Contracts

namespace Core0.OgCallViewBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCallViewBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT))), (.byBorrow, intT)] (.view .Shared (.record intT intT) (.default false)) []), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 3),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), (.record (.record intT intT) (.record intT intT)), intT, unitT, intT, (.record intT intT), intT]), 5),
    ((OgSpec.descriptor [] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 38),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.owned intT) []), 39)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 8)),
    (.declare 6 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 10)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [.Fst])) 11)),
    (.eval (.call 3 []) (.store (.Owner (6, [.Snd])) 12)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 13)),
    (.declare 1 14),
    (.eval (.atom (.lit (.int (7 : Int)))) (.store (.Owner (1, [.Fst])) 15)),
    (.eval (.call 3 []) (.store (.Owner (1, [.Snd])) 16)),
    (.declare 2 17)] ++
    [
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 18)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Snd, .Fst])) 19)),
    (.eval (.call 3 []) (.store (.Owner (2, [.Snd, .Snd])) 20)),
    (.perform (.watchMut 6 (2, []) []) 21),
    (.declare 5 22),
    (.declare 7 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (7, [])) 24)),
    (.eval (.call 5 [(.lend (.Owner (2, [])))]) (.store (.Owner (5, [])) 25)),
    (.perform (.lastMut 6) 26),
    (.openRegion .block 27),
    (.declare 3 28),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 29)),
    (.openRegion .block 30),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (2, [.Fst, .Fst])) 31)),
    (.fallTo 32),
    (.fallTo 33),
    (.perform (.watchMut 6 (2, []) []) 34)] ++
    [
    (.perform (.lastMut 6) 35),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 36),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCallViewBad.evidence = [
    [
    row 1 [(.record (.record off off) (.record off off)), off] [],
    row 2 [(.record (.record off off) (.record off off)), off] [((.lOpen .block), [])]],
    [
    row 3 [(.record off off)] [],
    row 4 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 5 [off, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [],
    row 6 [off, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [])],
    row 7 [off, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 10 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 11 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 12 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 13 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 14 [onBit, (.record off off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])]] ++
    [
    row 15 [onBit, (.record onBit off), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])],
    row 16 [onBit, (.record onBit onBit), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])],
    row 17 [onBit, (.record onBit onBit), (.record (.record off off) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])],
    row 18 [onBit, (.record off off), (.record (.record onBit onBit) (.record off off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])],
    row 19 [off, (.record off off), (.record (.record onBit onBit) (.record onBit off)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])],
    row 20 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])],
    row 21 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 6 (2, []) [])]),
    row 22 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 6 (2, []) [])]),
    row 23 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 6 (2, []) [])]),
    row 24 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 0)])] (([], []), [(.mk 6 (2, []) [])])],
    [
    row 37 [] []],
    [
    row 38 [off, (.record onBit onBit)] []],
    [
    row 39 [(.record (.record off off) (.record off off))] []]] := by rfl

theorem request_eq : request OgCallViewBad.ifc OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.main_rows
    OgCallViewBad.start OgCallViewBad.result OgCallViewBad.after := rfl

theorem verdict_type : validate11 OgCallViewBad.g OgCallViewBad.ifc OgCallViewBad.own OgCallViewBad.ph
    OgCallViewBad.evidence 0 OgCallViewBad.start OgCallViewBad.main_rows OgCallViewBad.result OgCallViewBad.after = false :=
  OgCallViewBad.verdict

end Core0.OgCallViewBad.Contracts

namespace Core0.OgCallViewHoldBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCallViewHoldBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT))), (.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.view .Shared (.record intT intT) (.default false)) []), 5),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record (.record intT intT) (.record intT intT))) [(.record intT intT), (.record (.record intT intT) (.record intT intT))]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) (.record intT intT)), (.record (.record intT intT) (.record intT intT)), intT, unitT, intT, intT, intT, intT]), 16),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.owned intT) []), 49)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.returnView 1 [.Fst]),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Fst])) 10)),
    (.eval (.call 7 []) (.store (.Owner (1, [.Snd])) 11)),
    (.declare 2 12),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 13)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd, .Fst])) 14)),
    (.eval (.call 7 []) (.store (.Owner (2, [.Snd, .Snd])) 15)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 17)] ++
    [
    (.declare 0 18),
    (.declare 5 19),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [])) 20)),
    (.eval (.call 2 [(.lend (.Owner (5, [])))]) (.store (.Owner (0, [])) 21)),
    (.declare 1 22),
    (.declare 6 23),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (6, [])) 24)),
    (.eval (.call 2 [(.lend (.Owner (6, [])))]) (.store (.Owner (1, [])) 25)),
    (.perform (.watchMut 5 (1, []) []) 26),
    (.declare 4 27),
    (.declare 7 28),
    (.borrow .Shared (.Owner (1, [])) 29),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.store (.Owner (7, [])) 30)),
    (.endChild 31),
    (.fallTo 32),
    (.eval (.atom (.move (7, []))) (.store (.Owner (4, [])) 33)),
    (.perform (.lastMut 5) 34)] ++
    [
    (.openRegion .block 35),
    (.declare 2 36),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [])) 37)),
    (.openRegion .block 38),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (1, [.Fst, .Fst])) 39)),
    (.fallTo 40),
    (.fallTo 41),
    (.perform (.watchMut 5 (1, []) []) 42),
    (.perform (.lastMut 5) 43),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 44),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCallViewHoldBad.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off))] [],
    row 6 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off))] [((.lOpen .block), [])]],
    [
    row 7 [off, (.record off off), (.record (.record off off) (.record off off))] [],
    row 8 [off, (.record off off), (.record (.record off off) (.record off off))] [((.lOpen .block), [])],
    row 9 [off, (.record off off), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, (.record onBit off), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 11 [off, (.record onBit onBit), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 12 [off, (.record onBit onBit), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 13 [off, (.record off off), (.record (.record onBit onBit) (.record off off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 14 [off, (.record off off), (.record (.record onBit onBit) (.record onBit off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 15 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 16 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, hole, off, off, off, off] [],
    row 17 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 18 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 20 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 21 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 22 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 23 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 24 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 25 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]] ++
    [
    row 26 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])] (([], []), [(.mk 5 (1, []) [])]),
    row 27 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])] (([], []), [(.mk 5 (1, []) [])]),
    row 28 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record onBit onBit) (.record onBit onBit)), off, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 6), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])] (([], []), [(.mk 5 (1, []) [])])],
    [
    row 45 [off] []],
    [
    row 46 [onBit] []],
    [
    row 47 [off, onBit] []],
    [
    row 48 [] []],
    [
    row 49 [(.record (.record off off) (.record off off))] []]] := by rfl

theorem request_eq : request OgCallViewHoldBad.ifc OgCallViewHoldBad.own OgCallViewHoldBad.ph OgCallViewHoldBad.main_rows
    OgCallViewHoldBad.start OgCallViewHoldBad.result OgCallViewHoldBad.after := rfl

theorem verdict_type : validate11 OgCallViewHoldBad.g OgCallViewHoldBad.ifc OgCallViewHoldBad.own OgCallViewHoldBad.ph
    OgCallViewHoldBad.evidence 0 OgCallViewHoldBad.start OgCallViewHoldBad.main_rows OgCallViewHoldBad.result OgCallViewHoldBad.after = false :=
  OgCallViewHoldBad.verdict

end Core0.OgCallViewHoldBad.Contracts

namespace Core0.OgCallViewTwo.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgCallViewTwo.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT))), (.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.view .Shared (.record intT intT) (.default false)) []), 5),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT))), (.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.owned intT) [intT, intT]), 7),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record (.record intT intT) (.record intT intT))) [(.record intT intT), (.record (.record intT intT) (.record intT intT))]), 16),
    ((OgSpec.descriptor [] (.owned unitT) [(.record (.record intT intT) (.record intT intT)), (.record (.record intT intT) (.record intT intT)), intT, intT]), 25),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byBorrow, (.record (.record intT intT) (.record intT intT)))] (.owned intT) []), 39),
    ((OgSpec.descriptor [] (.owned intT) []), 40)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst])), (.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd]))]))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.returnView 1 [.Fst]),
    (.openRegion .block 8),
    (.declare 2 9),
    (.declare 3 10),
    (.borrow .Shared (.Via 1 []) 11),
    (.eval (.call 8 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 12)),
    (.endChild 13),
    (.fallTo 14),
    (.eval (.atom (.move (3, []))) (.store (.Owner (2, [])) 15)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 17)] ++
    [
    (.declare 1 18),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Fst])) 19)),
    (.eval (.call 9 []) (.store (.Owner (1, [.Snd])) 20)),
    (.declare 2 21),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 22)),
    (.eval (.call 9 []) (.store (.Owner (2, [.Snd, .Fst])) 23)),
    (.eval (.call 9 []) (.store (.Owner (2, [.Snd, .Snd])) 24)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.declare 2 28),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 29)),
    (.eval (.call 3 [(.lend (.Owner (2, [])))]) (.store (.Owner (0, [])) 30)),
    (.declare 1 31),
    (.declare 3 32),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (3, [])) 33)),
    (.eval (.call 3 [(.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 34))] ++
    [
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 35)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgCallViewTwo.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off))] [],
    row 6 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off))] [((.lOpen .block), [])]],
    [
    row 7 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [],
    row 8 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [])],
    row 9 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 11 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 12 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, onBit] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 13 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 14 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 15 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 16 [off, (.record off off), (.record (.record off off) (.record off off))] [],
    row 17 [off, (.record off off), (.record (.record off off) (.record off off))] [((.lOpen .block), [])],
    row 18 [off, (.record off off), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 19 [off, (.record onBit off), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 20 [off, (.record onBit onBit), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 21 [off, (.record onBit onBit), (.record (.record off off) (.record off off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 22 [off, (.record off off), (.record (.record onBit onBit) (.record off off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 23 [off, (.record off off), (.record (.record onBit onBit) (.record onBit off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 24 [off, (.record off off), (.record (.record onBit onBit) (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 25 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [],
    row 26 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [])],
    row 27 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 29 [(.record (.record off off) (.record off off)), (.record (.record off off) (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 30 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 31 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 32 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 33 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record off off) (.record off off)), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 34 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record onBit onBit) (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]] ++
    [
    row 35 [(.record (.record onBit onBit) (.record onBit onBit)), (.record (.record onBit onBit) (.record onBit onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]],
    [
    row 36 [off] []],
    [
    row 37 [onBit] []],
    [
    row 38 [off, onBit] []],
    [
    row 39 [(.record (.record off off) (.record off off))] []],
    [
    row 40 [] []]] := by rfl

theorem request_eq : request OgCallViewTwo.ifc OgCallViewTwo.own OgCallViewTwo.ph OgCallViewTwo.main_rows
    OgCallViewTwo.start OgCallViewTwo.result OgCallViewTwo.after := rfl

theorem verdict_type : validate11 OgCallViewTwo.g OgCallViewTwo.ifc OgCallViewTwo.own OgCallViewTwo.ph
    OgCallViewTwo.evidence 0 OgCallViewTwo.start OgCallViewTwo.main_rows OgCallViewTwo.result OgCallViewTwo.after = true :=
  OgCallViewTwo.verdict

end Core0.OgCallViewTwo.Contracts

namespace Core0.OgClosureField.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgClosureField.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 21),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 23)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [.Fst])) 4)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd])) 5)),
    (.perform (.watchMut 3 (0, []) []) 6),
    (.borrow .Shared (.Owner (0, [.Snd])) 7),
    (.perform (.lastMut 3) 8),
    (.openRegion .block 9),
    (.declare 1 10),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (1, [])) 11)),
    (.openRegion .block 12),
    (.eval (.call 2 [(.lend (.Owner (0, [.Fst])))]) (.ignore 13)),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.ignore 14)),
    (.fallTo 15),
    (.fallTo 16),
    (.endChild 17)] ++
    [
    (.fallTo 18),
    (.perform (.watchMut 3 (0, []) []) 19),
    (.perform (.lastMut 3) 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgClosureField.evidence = [
    [
    row 1 [(.record off off), off, hole] [],
    row 2 [(.record off off), off, hole] [((.lOpen .block), [])],
    row 3 [(.record off off), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit off), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit onBit), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit onBit), off, hole] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 21 [] []],
    [
    row 22 [off] []],
    [
    row 23 [off] []]] := by rfl

theorem request_eq : request OgClosureField.ifc OgClosureField.own OgClosureField.ph OgClosureField.main_rows
    OgClosureField.start OgClosureField.result OgClosureField.after := rfl

theorem verdict_type : validate11 OgClosureField.g OgClosureField.ifc OgClosureField.own OgClosureField.ph
    OgClosureField.evidence 0 OgClosureField.start OgClosureField.main_rows OgClosureField.result OgClosureField.after = false :=
  OgClosureField.verdict

end Core0.OgClosureField.Contracts

namespace Core0.OgClosureLoop.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgClosureLoop.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 26)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.perform (.watchMut 3 (0, []) []) 7),
    (.openRegion (.iter 7 7) 8),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (3 : Int)))]) (.test 9 20)),
    (.openRegion .block 10),
    (.perform (.lastMut 3) 11),
    (.openRegion .block 12),
    (.openRegion .block 13),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 14)),
    (.fallTo 15),
    (.fallTo 16),
    (.perform (.watchMut 3 (0, []) []) 17)] ++
    [
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 18)),
    (.fallTo 19),
    .continueLoop,
    (.fallTo 21),
    (.perform (.lastMut 3) 22),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 23),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgClosureLoop.evidence = [
    [
    row 1 [off, off, hole] [],
    row 2 [off, off, hole] [((.lOpen .block), [])],
    row 3 [off, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 6 [onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 8 [onBit, onBit, hole] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 9 [onBit, onBit, hole] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 20 [onBit, onBit, hole] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])] ++
    [
    row 10 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 21 [onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 11 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 23 [onBit, onBit, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 15 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 17 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 18 [onBit, onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])]),
    row 19 [onBit, onBit, hole] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([], []), [(.mk 3 (0, []) [])])],
    [
    row 24 [] []],
    [
    row 25 [off, onBit] []],
    [
    row 26 [off] []]] := by rfl

theorem request_eq : request OgClosureLoop.ifc OgClosureLoop.own OgClosureLoop.ph OgClosureLoop.main_rows
    OgClosureLoop.start OgClosureLoop.result OgClosureLoop.after := rfl

theorem verdict_type : validate11 OgClosureLoop.g OgClosureLoop.ifc OgClosureLoop.own OgClosureLoop.ph
    OgClosureLoop.evidence 0 OgClosureLoop.start OgClosureLoop.main_rows OgClosureLoop.result OgClosureLoop.after = true :=
  OgClosureLoop.verdict

end Core0.OgClosureLoop.Contracts

namespace Core0.OgClosureLoopBad.Emitted.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgClosureLoopBad.Emitted.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 18),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 19),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 20),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 21)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.openRegion (.iter 5 5) 6),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Owner (0, [])))])), (.takeLiteral (.int (5 : Int)))]) (.test 7 14)),
    (.openRegion .block 8),
    (.openRegion .block 9),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 10)),
    (.fallTo 11),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.fallTo 13),
    .continueLoop,
    (.fallTo 15),
    (.perform (.last 2) 16),
    (.perform (.last 2) 17)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgClosureLoopBad.Emitted.evidence = [
    [
    row 1 [off, hole] [],
    row 2 [off, hole] [((.lOpen .block), [])],
    row 3 [off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 6 [onBit, hole] [((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 7 [onBit, hole] [((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 14 [onBit, hole] [((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 8 [onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 15 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 9 [onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 16 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 17 [onBit, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit, hole] [((.lOpen .block), []), ((.lOpen (.iter 5 5)), []), ((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 18 [] []],
    [
    row 19 [off] []],
    [
    row 20 [onBit, onBit] []],
    [
    row 21 [off] []]] := by rfl

theorem request_eq : request OgClosureLoopBad.Emitted.ifc OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph OgClosureLoopBad.Emitted.main_rows
    OgClosureLoopBad.Emitted.start OgClosureLoopBad.Emitted.result OgClosureLoopBad.Emitted.after := rfl

theorem verdict_type : validate11 OgClosureLoopBad.Emitted.g OgClosureLoopBad.Emitted.ifc OgClosureLoopBad.Emitted.own OgClosureLoopBad.Emitted.ph
    OgClosureLoopBad.Emitted.evidence 0 OgClosureLoopBad.Emitted.start OgClosureLoopBad.Emitted.main_rows OgClosureLoopBad.Emitted.result OgClosureLoopBad.Emitted.after = false :=
  OgClosureLoopBad.Emitted.verdict

end Core0.OgClosureLoopBad.Emitted.Contracts

namespace Core0.OgComputedIndex.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgComputedIndex.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 30)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 6 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3 : Int)))]) (.ignore 7)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeLiteral (.int (4 : Int)))]) (.ignore 8)),
    (.declare 1 9),
    (.eval (.call 1 []) (.store (.Owner (1, [])) 10)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeExpr (.call 1 []))]) (.ignore 11)),
    (.declare 2 12),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 13)),
    (.declare 3 14),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 15)),
    (.declare 4 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 17))] ++
    [
    (.declare 7 18),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (7, [])) 19)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 20),
    (.eval (.atom (.move (7, []))) (.store (.Owner (0, [])) 21)),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 22)),
    (.perform (.watch 5 (1, []) []) 23),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 24),
    (.perform (.touch 5) 25),
    (.perform (.last 5) 26),
    (.perform (.last 5) 27),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgComputedIndex.evidence = [
    [
    row 1 [off, off, off, off, off, hole, off, off] [],
    row 2 [off, off, off, off, off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 4 [off, off, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 6)])],
    row 5 [off, off, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])],
    row 6 [onBit, off, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])],
    row 7 [onBit, off, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])],
    row 8 [onBit, off, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 6)])],
    row 9 [onBit, off, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 10 [onBit, onBit, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]] ++
    [
    row 11 [onBit, onBit, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 12 [onBit, onBit, off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 13 [onBit, onBit, onBit, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 14 [onBit, onBit, onBit, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 15 [onBit, onBit, onBit, onBit, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 16 [onBit, onBit, onBit, onBit, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 17 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 18 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 19 [onBit, onBit, onBit, onBit, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 20 [onBit, onBit, onBit, onBit, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]] ++
    [
    row 21 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 22 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 23 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 24 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 25 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])] (([(5, (.loan (.loc (1, []))))], [(5, [])]), []),
    row 26 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])],
    row 27 [onBit, onBit, onBit, onBit, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 6)])]],
    [
    row 28 [] []],
    [
    row 29 [off, onBit] []],
    [
    row 30 [off, off] []]] := by rfl

theorem request_eq : request OgComputedIndex.ifc OgComputedIndex.own OgComputedIndex.ph OgComputedIndex.main_rows
    OgComputedIndex.start OgComputedIndex.result OgComputedIndex.after := rfl

theorem verdict_type : validate11 OgComputedIndex.g OgComputedIndex.ifc OgComputedIndex.own OgComputedIndex.ph
    OgComputedIndex.evidence 0 OgComputedIndex.start OgComputedIndex.main_rows OgComputedIndex.result OgComputedIndex.after = true :=
  OgComputedIndex.verdict

end Core0.OgComputedIndex.Contracts
