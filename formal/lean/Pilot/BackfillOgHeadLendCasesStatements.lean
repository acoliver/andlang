import Pilot.BackfillOgHeadLendCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgHeadLend.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHeadLend.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 3),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 7),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned intT) [intT, intT, intT, intT, intT, intT, intT, intT, intT, intT]), 13),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT)]), 51),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 57),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 58),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 59),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 60),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 61),
    ((OgSpec.descriptor [] (.owned intT) []), 62)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 2 9),
    (.declare 3 10),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (3, [])) 11)),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.eval (.call 8 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (1 : Int)))]) (.ignore 15)),
    (.declare 4 16),
    (.declare 1 17)] ++
    [
    (.declare 2 18),
    (.declare 3 19),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 20)),
    (.borrow .Shared (.Via 0 []) 21),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (1, [])) 22)),
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 23)),
    (.eval (.call 7 [(.takeExpr (.call 1 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]))]) (.store (.Owner (4, [])) 24)),
    (.endChild 25),
    (.fallTo 26),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 27 29)),
    (.openRegion .block 28),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.declare 7 30),
    (.declare 5 31),
    (.declare 6 32),
    (.borrow .Shared (.Via 0 []) 33),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (5, [])) 34))] ++
    [
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (5, [])))]) (.store (.Owner (6, [])) 35)),
    (.eval (.call 5 [(.lend (.Owner (6, []))), (.lend (.Via 1 [.Snd]))]) (.store (.Owner (7, [])) 36)),
    (.endChild 37),
    (.fallTo 38),
    (.eval (.atom (.copyInt (.Owner (7, [])))) (.test 39 41)),
    (.openRegion .block 40),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.declare 8 42),
    (.declare 10 43),
    (.declare 9 44),
    (.borrow .Shared (.Via 0 []) 45),
    (.eval (.call 9 [(.takeExpr (.call 0 [(.lend (.Via 1 []))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (9, [])) 46)),
    (.eval (.call 9 [(.takeExpr (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (9, [])))])), (.takeLiteral (.int (4 : Int)))]) (.store (.Owner (10, [])) 47)),
    (.endChild 48),
    (.fallTo 49),
    (.eval (.atom (.move (10, []))) (.store (.Owner (8, [])) 50)),
    (.eval (.atom (.move (8, []))) .give)] ++
    [
    (.openRegion .block 52),
    (.declare 0 53),
    (.eval (.call 10 []) (.store (.Owner (0, [.Fst])) 54)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (0, [.Snd])) 55)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 56)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHeadLend.evidence = [
    [
    row 1 [(.record off off)] [],
    row 2 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 3 [off, off, off] [],
    row 4 [off, off, off] [((.lOpen .block), [])],
    row 5 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 6 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 7 [(.record off off), off, off, off] [],
    row 8 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 9 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 11 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 12 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 13 [(.record off off), off, off, off, off, off, off, off, off, off, off] [],
    row 14 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 15 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 16 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 17 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 18 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 19 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 20 [(.record off off), off, off, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 21 [(.record off off), off, off, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 22 [(.record off off), onBit, off, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 23 [(.record off off), onBit, onBit, onBit, off, off, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 24 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 25 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 26 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 27 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 29 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 28 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 30 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 31 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 32 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 33 [(.record off off), onBit, onBit, onBit, onBit, off, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 34 [(.record off off), onBit, onBit, onBit, onBit, onBit, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 35 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 36 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 37 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 38 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 39 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 41 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 40 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 42 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]] ++
    [
    row 43 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 44 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 45 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 46 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 47 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, onBit, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 48 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 49 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 50 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 10), (.retireLocal 8), (.retireLocal 6), (.retireLocal 5), (.retireLocal 7), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 51 [(.record off off)] [],
    row 52 [(.record off off)] [((.lOpen .block), [])],
    row 53 [(.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 54 [(.record onBit off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 55 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 57 [off, off] []],
    [
    row 58 [off] []],
    [
    row 59 [onBit] []],
    [
    row 60 [off, onBit] []],
    [
    row 61 [onBit, onBit] []],
    [
    row 62 [] []]] := by rfl

theorem request_eq : request OgHeadLend.ifc OgHeadLend.own OgHeadLend.ph OgHeadLend.main_rows
    OgHeadLend.start OgHeadLend.result OgHeadLend.after := rfl

theorem verdict_type : validate11 OgHeadLend.g OgHeadLend.ifc OgHeadLend.own OgHeadLend.ph
    OgHeadLend.evidence 0 OgHeadLend.start OgHeadLend.main_rows OgHeadLend.result OgHeadLend.after = true :=
  OgHeadLend.verdict

end Core0.OgHeadLend.Contracts

namespace Core0.OgHeadLendBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHeadLendBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 3),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 7),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned intT) []), 13),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned intT) [intT, intT, intT, intT, intT, intT, intT]), 16),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT)]), 42),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 49),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 50),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 51),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 52),
    ((OgSpec.descriptor [] (.owned intT) []), 53)]
    ([
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 4),
    (.declare 2 5),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.declare 2 9),
    (.declare 3 10),
    (.eval (.call 8 [(.takeExpr (.call 7 [(.lend (.Via 0 [.Fst]))]))]) (.store (.Owner (3, [])) 11)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 12)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (2 : Int)))]) (.ignore 15)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) .give),
    (.openRegion .block 17)] ++
    [
    (.eval (.call 9 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (1 : Int)))]) (.ignore 18)),
    (.declare 4 19),
    (.declare 1 20),
    (.declare 2 21),
    (.declare 3 22),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 23)),
    (.borrow .Shared (.Via 0 []) 24),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.store (.Owner (1, [])) 25)),
    (.eval (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 26)),
    (.eval (.call 8 [(.takeExpr (.call 1 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]))]) (.store (.Owner (4, [])) 27)),
    (.endChild 28),
    (.fallTo 29),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 30 32)),
    (.openRegion .block 31),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.declare 5 33),
    (.declare 7 34)] ++
    [
    (.declare 6 35),
    (.borrow .Shared (.Via 0 []) 36),
    (.eval (.call 10 [(.takeExpr (.call 0 [(.lend (.Via 1 []))])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (6, [])) 37)),
    (.eval (.call 10 [(.takeExpr (.call 2 [(.lend (.Via 1 [])), (.lend (.Owner (6, [])))])), (.takeLiteral (.int (4 : Int)))]) (.store (.Owner (7, [])) 38)),
    (.endChild 39),
    (.fallTo 40),
    (.eval (.atom (.move (7, []))) (.store (.Owner (5, [])) 41)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 43),
    (.declare 0 44),
    (.eval (.call 11 []) (.store (.Owner (0, [.Fst])) 45)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (0, [.Snd])) 46)),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 47)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHeadLendBad.evidence = [
    [
    row 1 [(.record off off)] [],
    row 2 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 3 [off, off, off] [],
    row 4 [off, off, off] [((.lOpen .block), [])],
    row 5 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 6 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 7 [(.record off off), off, off, off] [],
    row 8 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 9 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 11 [(.record off off), off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 12 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 13 [(.record off off)] [],
    row 14 [(.record off off)] [((.lOpen .block), [])],
    row 15 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 16 [(.record off off), off, off, off, off, off, off, off] [],
    row 17 [(.record off off), off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 18 [(.record off off), off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 19 [(.record off off), off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 20 [(.record off off), off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])],
    row 21 [(.record off off), off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 22 [(.record off off), off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 23 [(.record off off), off, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])],
    row 24 [(.record off off), off, off, onBit, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4)])]],
    [
    row 42 [(.record off off)] [],
    row 43 [(.record off off)] [((.lOpen .block), [])],
    row 44 [(.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 45 [(.record onBit off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 46 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 47 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 48 [off, off] []],
    [
    row 49 [off] []],
    [
    row 50 [onBit] []],
    [
    row 51 [off, onBit] []],
    [
    row 52 [onBit, onBit] []],
    [
    row 53 [] []]] := by rfl

theorem request_eq : request OgHeadLendBad.ifc OgHeadLendBad.own OgHeadLendBad.ph OgHeadLendBad.main_rows
    OgHeadLendBad.start OgHeadLendBad.result OgHeadLendBad.after := rfl

theorem verdict_type : validate11 OgHeadLendBad.g OgHeadLendBad.ifc OgHeadLendBad.own OgHeadLendBad.ph
    OgHeadLendBad.evidence 0 OgHeadLendBad.start OgHeadLendBad.main_rows OgHeadLendBad.result OgHeadLendBad.after = false :=
  OgHeadLendBad.verdict

end Core0.OgHeadLendBad.Contracts

namespace Core0.OgHeldViaBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHeldViaBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned intT) []), 7),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byMut, (.record intT intT))] (.owned unitT) [intT]), 10),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT)]), 18),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [] (.owned intT) []), 29)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.declare 3 4),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (3, [])) 5)),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 6 []) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 11),
    (.declare 2 12),
    (.borrow .Shared (.Via 1 []) 13),
    (.eval (.call 1 [(.lend (.Via 2 []))]) (.store (.Owner (2, [])) 14)),
    (.eval (.call 0 [(.lend (.Via 2 [])), (.lend (.Owner (2, [])))]) (.ignore 15)),
    (.endChild 16),
    (.fallTo 17)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 19),
    (.declare 0 20),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst])) 21)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 22)),
    (.declare 1 23),
    (.eval (.call 6 []) (.store (.Owner (1, [.Fst])) 24)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Snd])) 25)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHeldViaBad.evidence = [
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
    row 10 [(.record off off), (.record off off), off] [],
    row 11 [(.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 12 [(.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 13 [(.record off off), (.record off off), off] [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 18 [(.record off off), (.record off off)] [],
    row 19 [(.record off off), (.record off off)] [((.lOpen .block), [])],
    row 20 [(.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record onBit off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 24 [(.record onBit onBit), (.record onBit off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 25 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 27 [off] []],
    [
    row 28 [off, off] []],
    [
    row 29 [] []]] := by rfl

theorem request_eq : request OgHeldViaBad.ifc OgHeldViaBad.own OgHeldViaBad.ph OgHeldViaBad.main_rows
    OgHeldViaBad.start OgHeldViaBad.result OgHeldViaBad.after := rfl

theorem verdict_type : validate11 OgHeldViaBad.g OgHeldViaBad.ifc OgHeldViaBad.own OgHeldViaBad.ph
    OgHeldViaBad.evidence 0 OgHeldViaBad.start OgHeldViaBad.main_rows OgHeldViaBad.result OgHeldViaBad.after = false :=
  OgHeldViaBad.verdict

end Core0.OgHeldViaBad.Contracts

namespace Core0.OgHoist.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHoist.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 11),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byMut, intT), (.byBorrow, intT)] (.owned unitT) [intT]), 14),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) [(.record intT intT)]), 19),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, (.record intT intT), intT, intT, (.record intT intT)]), 26),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 65),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 66),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 67),
    ((OgSpec.descriptor [] (.owned intT) []), 68),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 69),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 70)]
    ([
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 8 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.ignore 7)),
    (.declare 1 8),
    (.eval (.call 9 []) (.store (.Owner (1, [])) 9)),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Via 0 []))]))]))]) (.ignore 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.eval (.call 8 [(.lend (.Via 1 [])), (.takeExpr (.call 10 [(.lend (.Via 0 [])), (.lend (.Via 2 []))]))]) (.ignore 13)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 15),
    (.declare 3 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 17))] ++
    [
    (.eval (.call 8 [(.lend (.Via 1 [])), (.takeExpr (.call 10 [(.lend (.Via 0 [])), (.lend (.Owner (3, [])))]))]) (.ignore 18)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 20),
    (.declare 3 21),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 22)),
    (.eval (.call 10 [(.lend (.Via 0 [])), (.lend (.Owner (2, [.Fst])))]) (.store (.Owner (3, [.Fst])) 23)),
    (.eval (.atom (.move (2, [.Snd]))) (.store (.Owner (3, [.Snd])) 24)),
    (.eval (.call 11 [(.lend (.Via 1 [])), (.takeMove (3, []))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 27),
    (.declare 0 28),
    (.eval (.call 9 []) (.store (.Owner (0, [])) 29)),
    (.declare 1 30),
    (.eval (.call 9 []) (.store (.Owner (1, [])) 31)),
    (.declare 2 32),
    (.eval (.call 9 []) (.store (.Owner (2, [])) 33)),
    (.declare 6 34)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 35)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (6, [.Fst])) 36)),
    (.eval (.call 9 []) (.store (.Owner (6, [.Snd])) 37)),
    (.eval (.call 11 [(.lend (.Owner (1, []))), (.takeMove (6, []))]) (.ignore 38)),
    (.declare 3 39),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 40)),
    (.declare 7 41),
    (.borrow .Shared (.Owner (3, [])) 42),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 43)),
    (.eval (.call 2 [(.lend (.Owner (3, []))), (.lend (.Owner (0, []))), (.lend (.Owner (7, [])))]) (.ignore 44)),
    (.endChild 45),
    (.fallTo 46),
    (.declare 8 47),
    (.borrow .Shared (.Owner (3, [])) 48),
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.store (.Owner (8, [])) 49)),
    (.eval (.call 3 [(.lend (.Owner (3, []))), (.lend (.Owner (0, []))), (.lend (.Owner (8, [])))]) (.ignore 50)),
    (.endChild 51)] ++
    [
    (.fallTo 52),
    (.declare 4 53),
    (.eval (.call 9 []) (.store (.Owner (4, [])) 54)),
    (.declare 9 55),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (9, [])) 56)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (9, [.Fst])) 57)),
    (.eval (.call 9 []) (.store (.Owner (9, [.Snd])) 58)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Owner (4, []))), (.takeMove (9, []))]) (.ignore 59)),
    (.declare 5 60),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (5, [])) 61)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 62),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 63),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 64),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHoist.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, off] [],
    row 6 [off, off] [((.lOpen .block), [])],
    row 7 [off, off] [((.lOpen .block), [])],
    row 8 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 11 [off, off, off] [],
    row 12 [off, off, off] [((.lOpen .block), [])],
    row 13 [off, off, off] [((.lOpen .block), [])]],
    [
    row 14 [off, off, off, off] [],
    row 15 [off, off, off, off] [((.lOpen .block), [])],
    row 16 [off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 17 [off, off, off, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 18 [off, off, off, onBit] [((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 19 [off, off, (.record onBit onBit), (.record off off)] [],
    row 20 [off, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [])],
    row 21 [off, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 22 [off, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])],
    row 23 [off, off, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])],
    row 24 [off, off, (.record onBit off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3)])],
    row 25 [off, off, (.record onBit off), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 26 [off, off, off, off, off, off, (.record off off), off, off, (.record off off)] [],
    row 27 [off, off, off, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [])],
    row 28 [off, off, off, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [onBit, off, off, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [onBit, off, off, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [onBit, onBit, off, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [onBit, onBit, off, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [onBit, onBit, onBit, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, onBit, onBit, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, onBit, onBit, off, off, off, (.record onBit onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 36 [onBit, onBit, onBit, off, off, off, (.record onBit onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [onBit, onBit, onBit, off, off, off, (.record onBit onBit), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, onBit, onBit, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, onBit, onBit, off, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, onBit, onBit, onBit, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, onBit, onBit, onBit, off, off, (.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, onBit, onBit, onBit, off, off, (.record off off), off, off, (.record off off)] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, off, (.record off off)] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, off, (.record off off)] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, off, (.record off off)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 46 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, off, (.record off off)] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, off, (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, off, (.record off off)] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, onBit, (.record off off)] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, onBit, (.record off off)] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, onBit, (.record off off)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, onBit, onBit, off, off, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, onBit, onBit, onBit, onBit, off, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, onBit, onBit, onBit, off, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 56 [onBit, onBit, onBit, onBit, onBit, off, (.record off off), onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [onBit, onBit, onBit, onBit, onBit, off, (.record off off), onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, onBit, onBit, onBit, off, (.record off off), onBit, onBit, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, onBit, onBit, onBit, off, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, onBit, onBit, onBit, off, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, onBit, onBit, onBit, onBit, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, onBit, onBit, onBit, onBit, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, onBit, onBit, onBit, onBit, onBit, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, onBit, onBit, onBit, onBit, (.record off off), onBit, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 4), (.retireLocal 8), (.retireLocal 7), (.retireLocal 3), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 65 [off] []],
    [
    row 66 [onBit] []],
    [
    row 67 [off, onBit] []],
    [
    row 68 [] []],
    [
    row 69 [off, off] []],
    [
    row 70 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgHoist.ifc OgHoist.own OgHoist.ph OgHoist.main_rows
    OgHoist.start OgHoist.result OgHoist.after := rfl

theorem verdict_type : validate11 OgHoist.g OgHoist.ifc OgHoist.own OgHoist.ph
    OgHoist.evidence 0 OgHoist.start OgHoist.main_rows OgHoist.result OgHoist.after = true :=
  OgHoist.verdict

end Core0.OgHoist.Contracts

namespace Core0.OgHoistBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHoistBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byMut, intT), (.byBorrow, intT)] (.owned unitT) [intT, intT]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT]), 14),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 31)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 5)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]))]) (.ignore 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 10)),
    (.declare 3 11),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 3 [(.lend (.Via 1 [])), (.takeExpr (.call 7 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]))]) (.ignore 13)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 15),
    (.declare 0 16),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 17))] ++
    [
    (.declare 1 18),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 19)),
    (.declare 2 20),
    (.borrow .Shared (.Owner (1, [])) 21),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 22)),
    (.eval (.call 1 [(.lend (.Owner (1, []))), (.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 23)),
    (.endChild 24),
    (.fallTo 25),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 26),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHoistBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 7 [off, off, off, off, off] [],
    row 8 [off, off, off, off, off] [((.lOpen .block), [])],
    row 9 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 10 [off, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 11 [off, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4)])],
    row 12 [off, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4)])],
    row 13 [off, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4)])]],
    [
    row 14 [off, off, off] [],
    row 15 [off, off, off] [((.lOpen .block), [])],
    row 16 [off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 19 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 20 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 21 [onBit, onBit, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 27 [off, onBit] []],
    [
    row 28 [] []],
    [
    row 29 [off] []],
    [
    row 30 [onBit] []],
    [
    row 31 [off, off] []]] := by rfl

theorem request_eq : request OgHoistBad.ifc OgHoistBad.own OgHoistBad.ph OgHoistBad.main_rows
    OgHoistBad.start OgHoistBad.result OgHoistBad.after := rfl

theorem verdict_type : validate11 OgHoistBad.g OgHoistBad.ifc OgHoistBad.own OgHoistBad.ph
    OgHoistBad.evidence 0 OgHoistBad.start OgHoistBad.main_rows OgHoistBad.result OgHoistBad.after = false :=
  OgHoistBad.verdict

end Core0.OgHoistBad.Contracts
