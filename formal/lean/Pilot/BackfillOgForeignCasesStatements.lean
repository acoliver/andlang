import Pilot.BackfillOgForeignCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgForeign.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForeign.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [intT, intT, intT, intT, intT, intT, (.record intT (.record unitT intT)), (.record intT (.record unitT intT))]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record unitT intT)), intT]), 37),
    ((OgSpec.descriptor [] (.owned intT) []), 50),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 51),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 52),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 53),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 54),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 55),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 56)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.openRegion .block 4),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 5)),
    (.fallTo 6),
    (.eval (.atom (.move (0, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 10)),
    (.declare 2 11),
    (.openRegion .block 12),
    (.declare 6 13),
    (.declare 3 14),
    (.declare 4 15),
    (.declare 5 16),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.borrow .Shared (.Owner (3, [])) 18),
    (.eval (.call 5 [(.lend (.Via 1 []))]) (.store (.Owner (4, [])) 19)),
    (.borrow .Shared (.Owner (4, [])) 20),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 21)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (6, [])) 22)),
    (.endChild 23),
    (.fallTo 24),
    (.endChild 25),
    (.fallTo 26),
    (.eval (.atom (.move (6, []))) (.store (.Owner (2, [])) 27)),
    (.fallTo 28),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.int (0 : Int)))]) (.test 29 33)),
    (.openRegion .block 30),
    (.declare 7 31),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (7, [])) 32)),
    (.eval (.atom (.move (7, []))) .give),
    (.declare 8 34)] ++
    [
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (8, [])) 35)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (8, [.Snd, .Snd])) 36)),
    (.eval (.atom (.move (8, []))) .give),
    (.openRegion .block 38),
    (.declare 2 39),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 40)),
    (.declare 0 41),
    (.openRegion .block 42),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 43)),
    (.fallTo 44),
    (.declare 1 45),
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 46)),
    (.eval (.call 8 [(.takeExpr (.call 0 [])), (.takeLiteral (.int (0 : Int)))]) (.ignore 47)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0 : Int)))]) (.ignore 48)),
    (.eval (.call 9 [(.lend (.Owner (1, [])))]) (.ignore 49)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForeign.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 7 [off, off, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [],
    row 8 [off, off, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [])],
    row 9 [off, off, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, onBit, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 11 [off, onBit, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 12 [off, onBit, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 13 [off, onBit, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 14 [off, onBit, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 15 [off, onBit, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 16 [off, onBit, off, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 17 [off, onBit, off, onBit, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 18 [off, onBit, off, onBit, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 19 [off, onBit, off, onBit, onBit, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 20 [off, onBit, off, onBit, onBit, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 21 [off, onBit, off, onBit, onBit, onBit, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 22 [off, onBit, off, onBit, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 23 [off, onBit, off, onBit, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [(.lHidden, []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 24 [off, onBit, off, onBit, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 25 [off, onBit, off, onBit, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 26 [off, onBit, off, onBit, onBit, onBit, onBit, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 27 [off, onBit, onBit, onBit, onBit, onBit, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 28 [off, onBit, onBit, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 29 [off, onBit, onBit, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 33 [off, onBit, onBit, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 30 [off, onBit, onBit, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 34 [off, onBit, onBit, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 1)])],
    row 31 [off, onBit, onBit, off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 35 [off, onBit, onBit, off, off, off, off, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 1)])],
    row 32 [off, onBit, onBit, off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 36 [off, off, onBit, off, off, off, off, (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 37 [off, (.record off (.record hole off)), off] [],
    row 38 [off, (.record off (.record hole off)), off] [((.lOpen .block), [])],
    row 39 [off, (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 40 [off, (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 41 [off, (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 42 [off, (.record off (.record hole off)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 43 [onBit, (.record off (.record hole off)), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 44 [onBit, (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 45 [onBit, (.record off (.record hole off)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 46 [onBit, (.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]] ++
    [
    row 47 [onBit, (.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 48 [onBit, (.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])],
    row 49 [onBit, (.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]],
    [
    row 50 [] []],
    [
    row 51 [off, off, off] []],
    [
    row 52 [off] []],
    [
    row 53 [off] []],
    [
    row 54 [off, onBit] []],
    [
    row 55 [onBit, onBit] []],
    [
    row 56 [(.record off (.record hole off))] []]] := by rfl

theorem request_eq : request OgForeign.ifc OgForeign.own OgForeign.ph OgForeign.main_rows
    OgForeign.start OgForeign.result OgForeign.after := rfl

theorem verdict_type : validate11 OgForeign.g OgForeign.ifc OgForeign.own OgForeign.ph
    OgForeign.evidence 0 OgForeign.start OgForeign.main_rows OgForeign.result OgForeign.after = true :=
  OgForeign.verdict

end Core0.OgForeign.Contracts

namespace Core0.OgForeignBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgForeignBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [unitT, intT, unitT, intT, intT, intT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 39)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 4)),
    (.perform (.watch 0 (4, []) []) 5),
    (.declare 1 6),
    (.eval (.call 1 []) (.store (.Owner (1, [])) 7)),
    (.perform (.watch 2 (1, []) []) 8),
    (.declare 3 9),
    (.openRegion .block 10),
    (.declare 8 11),
    (.declare 5 12),
    (.declare 6 13),
    (.declare 7 14),
    (.perform (.touch 0) 15),
    (.eval (.call 3 [(.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 16)),
    (.borrow .Shared (.Owner (5, [])) 17)] ++
    [
    (.perform (.touch 0) 18),
    (.eval (.call 3 [(.lend (.Owner (4, [])))]) (.store (.Owner (6, [])) 19)),
    (.borrow .Shared (.Owner (6, [])) 20),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 21)),
    (.eval (.call 2 [(.lend (.Owner (5, []))), (.lend (.Owner (6, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 22)),
    (.endChild 23),
    (.fallTo 24),
    (.endChild 25),
    (.fallTo 26),
    (.eval (.atom (.move (8, []))) (.store (.Owner (3, [])) 27)),
    (.perform (.last 0) 28),
    (.fallTo 29),
    (.perform (.last 0) 30),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 31),
    (.perform (.touch 2) 32),
    (.perform (.last 2) 33),
    (.perform (.last 0) 34)] ++
    [
    (.perform (.last 2) 35),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgForeignBad.evidence = [
    [
    row 1 [hole, off, hole, off, off, off, off, off, off] [],
    row 2 [hole, off, hole, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 3 [hole, off, hole, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [hole, off, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [hole, off, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])] (([(0, (.loan (.loc (4, []))))], [(0, [])]), []),
    row 6 [hole, off, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, []))))], [(0, [])]), []),
    row 7 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, []))))], [(0, [])]), []),
    row 8 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 9 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 10 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])] ++
    [
    row 11 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 12 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 13 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 14 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 15 [hole, onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 16 [hole, onBit, hole, off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 17 [hole, onBit, hole, off, onBit, onBit, off, off, off] [((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 18 [hole, onBit, hole, off, onBit, onBit, off, off, off] [((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 19 [hole, onBit, hole, off, onBit, onBit, onBit, off, off] [((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []),
    row 20 [hole, onBit, hole, off, onBit, onBit, onBit, off, off] [((.lChild .Shared (.loc (6, [])) (.mk [] (.loc (6, []))) [(.Shared, (.loc (6, [])))]), []), ((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])] (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])],
    [
    row 36 [] []],
    [
    row 37 [off, off, off] []],
    [
    row 38 [off] []],
    [
    row 39 [off] []]] := by rfl

theorem request_eq : request OgForeignBad.ifc OgForeignBad.own OgForeignBad.ph OgForeignBad.main_rows
    OgForeignBad.start OgForeignBad.result OgForeignBad.after := rfl

theorem verdict_type : validate11 OgForeignBad.g OgForeignBad.ifc OgForeignBad.own OgForeignBad.ph
    OgForeignBad.evidence 0 OgForeignBad.start OgForeignBad.main_rows OgForeignBad.result OgForeignBad.after = false :=
  OgForeignBad.verdict

end Core0.OgForeignBad.Contracts

namespace Core0.OgFormatCallBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFormatCallBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, intT]), 4),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 19),
    ((OgSpec.descriptor [] (.owned intT) []), 20)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 5),
    (.declare 3 6),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 7)),
    (.declare 0 8),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 9)),
    (.perform (.watch 1 (0, []) []) 10),
    (.declare 2 11),
    (.declare 4 12),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 13)),
    (.perform (.touch 1) 14),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 15)),
    (.perform (.last 1) 16),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 17)] ++
    [
    (.perform (.last 1) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFormatCallBad.evidence = [
    [
    row 1 [off] [],
    row 2 [off] [((.lOpen .block), [])],
    row 3 [off] [((.lOpen .block), [])]],
    [
    row 4 [off, hole, off, off, off] [],
    row 5 [off, hole, off, off, off] [((.lOpen .block), [])],
    row 6 [off, hole, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 7 [off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [off, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 9 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 10 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 11 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 12 [onBit, hole, off, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 19 [off] []],
    [
    row 20 [] []]] := by rfl

theorem request_eq : request OgFormatCallBad.ifc OgFormatCallBad.own OgFormatCallBad.ph OgFormatCallBad.main_rows
    OgFormatCallBad.start OgFormatCallBad.result OgFormatCallBad.after := rfl

theorem verdict_type : validate11 OgFormatCallBad.g OgFormatCallBad.ifc OgFormatCallBad.own OgFormatCallBad.ph
    OgFormatCallBad.evidence 0 OgFormatCallBad.start OgFormatCallBad.main_rows OgFormatCallBad.result OgFormatCallBad.after = false :=
  OgFormatCallBad.verdict

end Core0.OgFormatCallBad.Contracts

namespace Core0.OgFormatHoldBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFormatHoldBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 6),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT]), 10),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 26),
    ((OgSpec.descriptor [] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 30)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 2 8),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))])), (.takeExpr (.call 5 [(.lend (.Via 1 []))]))]))]) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 11),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.declare 1 14),
    (.declare 4 15),
    (.declare 2 16),
    (.declare 3 17)] ++
    [
    (.borrow .Shared (.Owner (0, [])) 18),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 19)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 20)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 21)),
    (.endChild 22),
    (.fallTo 23),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 24)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFormatHoldBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, off, off] [],
    row 7 [off, off, off] [((.lOpen .block), [])],
    row 8 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 10 [off, off, off, off, off] [],
    row 11 [off, off, off, off, off] [((.lOpen .block), [])],
    row 12 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 15 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 16 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 17 [onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])],
    row 18 [onBit, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 26 [off] []],
    [
    row 27 [] []],
    [
    row 28 [off] []],
    [
    row 29 [onBit, onBit] []],
    [
    row 30 [onBit] []]] := by rfl

theorem request_eq : request OgFormatHoldBad.ifc OgFormatHoldBad.own OgFormatHoldBad.ph OgFormatHoldBad.main_rows
    OgFormatHoldBad.start OgFormatHoldBad.result OgFormatHoldBad.after := rfl

theorem verdict_type : validate11 OgFormatHoldBad.g OgFormatHoldBad.ifc OgFormatHoldBad.own OgFormatHoldBad.ph
    OgFormatHoldBad.evidence 0 OgFormatHoldBad.start OgFormatHoldBad.main_rows OgFormatHoldBad.result OgFormatHoldBad.after = false :=
  OgFormatHoldBad.verdict

end Core0.OgFormatHoldBad.Contracts

namespace Core0.OgFormatTemp.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFormatTemp.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 7),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) [intT, intT]), 11),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT, intT, intT, intT, intT, intT, intT, intT]), 19),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT)]), 40),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 46),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 48),
    ((OgSpec.descriptor [] (.owned intT) []), 49),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 50)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.perform (.inspect (.copyInt (.Via 0 [.Fst]))) 4),
    (.perform (.inspect (.copyInt (.Via 0 [.Snd]))) 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 2 13),
    (.eval (.call 1 [(.lend (.Via 1 []))]) (.store (.Owner (2, [])) 14)),
    (.declare 3 15),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 17))] ++
    [
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeMove (3, []))]) (.ignore 18)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 20),
    (.declare 1 21),
    (.eval (.call 8 []) (.store (.Owner (1, [])) 22)),
    (.declare 3 23),
    (.declare 4 24),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (3, [])) 25)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 26)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 27)),
    (.declare 5 28),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (5, [])) 29)),
    (.perform (.inspect (.copyInt (.Via 0 [.Snd]))) 30),
    (.declare 2 31),
    (.declare 6 32),
    (.declare 7 33),
    (.perform (.inspect (.copyInt (.Via 0 [.Snd]))) 34)] ++
    [
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (6, [])) 35)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (7, [])) 36)),
    (.eval (.call 1 [(.lend (.Owner (7, [])))]) (.store (.Owner (2, [])) 37)),
    (.declare 8 38),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (1, [])))]))]))]) (.store (.Owner (8, [])) 39)),
    (.eval (.atom (.move (8, []))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.call 8 []) (.store (.Owner (0, [.Fst])) 43)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (0, [.Snd])) 44)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 45)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFormatTemp.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 7 [off, off] [],
    row 8 [off, off] [((.lOpen .block), [])],
    row 9 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 11 [off, off, off, off] [],
    row 12 [off, off, off, off] [((.lOpen .block), [])],
    row 13 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 14 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 15 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 16 [off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 17 [off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 18 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 19 [(.record off off), off, off, off, off, off, off, off, off] [],
    row 20 [(.record off off), off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 21 [(.record off off), off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 22 [(.record off off), onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 23 [(.record off off), onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 24 [(.record off off), onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 25 [(.record off off), onBit, off, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 26 [(.record off off), onBit, off, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 27 [(.record off off), onBit, off, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 28 [(.record off off), onBit, off, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 29 [(.record off off), onBit, off, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 30 [(.record off off), onBit, off, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 31 [(.record off off), onBit, off, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 32 [(.record off off), onBit, off, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 33 [(.record off off), onBit, off, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 34 [(.record off off), onBit, off, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 35 [(.record off off), onBit, off, onBit, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 36 [(.record off off), onBit, off, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 37 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])],
    row 38 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 39 [(.record off off), onBit, onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]],
    [
    row 40 [(.record off off)] [],
    row 41 [(.record off off)] [((.lOpen .block), [])],
    row 42 [(.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [(.record onBit off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 44 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 45 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 46 [off] []],
    [
    row 47 [onBit] []],
    [
    row 48 [off, onBit] []],
    [
    row 49 [] []],
    [
    row 50 [off, onBit] []]] := by rfl

theorem request_eq : request OgFormatTemp.ifc OgFormatTemp.own OgFormatTemp.ph OgFormatTemp.main_rows
    OgFormatTemp.start OgFormatTemp.result OgFormatTemp.after := rfl

theorem verdict_type : validate11 OgFormatTemp.g OgFormatTemp.ifc OgFormatTemp.own OgFormatTemp.ph
    OgFormatTemp.evidence 0 OgFormatTemp.start OgFormatTemp.main_rows OgFormatTemp.result OgFormatTemp.after = true :=
  OgFormatTemp.verdict

end Core0.OgFormatTemp.Contracts

namespace Core0.OgFormatTempBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFormatTempBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 6),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, intT, intT]), 10),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 29),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 30)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 9)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 11),
    (.declare 3 12),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 13)),
    (.declare 0 14),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 15)),
    (.perform (.watch 1 (0, []) []) 16),
    (.declare 2 17)] ++
    [
    (.declare 4 18),
    (.declare 5 19),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 20)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 21)),
    (.eval (.call 1 [(.lend (.Owner (5, [])))]) (.store (.Owner (2, [])) 22)),
    (.perform (.touch 1) 23),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 24),
    (.perform (.last 1) 25),
    (.perform (.last 1) 26),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFormatTempBad.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, off] [],
    row 7 [off, off] [((.lOpen .block), [])],
    row 8 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 10 [off, hole, off, off, off, off] [],
    row 11 [off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 12 [off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 13 [off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 14 [off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 15 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 16 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 17 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 18 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 19 [onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 27 [off] []],
    [
    row 28 [] []],
    [
    row 29 [off] []],
    [
    row 30 [onBit] []]] := by rfl

theorem request_eq : request OgFormatTempBad.ifc OgFormatTempBad.own OgFormatTempBad.ph OgFormatTempBad.main_rows
    OgFormatTempBad.start OgFormatTempBad.result OgFormatTempBad.after := rfl

theorem verdict_type : validate11 OgFormatTempBad.g OgFormatTempBad.ifc OgFormatTempBad.own OgFormatTempBad.ph
    OgFormatTempBad.evidence 0 OgFormatTempBad.start OgFormatTempBad.main_rows OgFormatTempBad.result OgFormatTempBad.after = false :=
  OgFormatTempBad.verdict

end Core0.OgFormatTempBad.Contracts

namespace Core0.OgFormatValue.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFormatValue.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT]), 6),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 36)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.declare 1 4),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 0 8),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 9)),
    (.declare 1 10),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (1, [])) 11)),
    (.declare 2 12),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 13),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 14),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 15)),
    (.declare 3 16),
    (.eval (.call 4 []) (.store (.Owner (3, [])) 17))] ++
    [
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 18),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.takeLiteral (.int (0 : Int)))]) (.ignore 19)),
    (.declare 4 20),
    (.declare 5 21),
    (.declare 6 22),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [])) 23)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 24),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 25)),
    (.eval (.call 0 [(.lend (.Owner (6, [])))]) (.store (.Owner (4, [])) 26)),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 27)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 28),
    (.eval (.call 2 [(.lend (.Owner (3, [])))]) (.ignore 29)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 30),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 31),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFormatValue.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [])],
    row 4 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, off, off, off, off, off, off] [],
    row 7 [off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 8 [off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 11 [onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 13 [onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 14 [onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 15 [onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 16 [onBit, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 17 [onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 18 [onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 19 [onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 20 [onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 21 [onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 22 [onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 23 [onBit, onBit, onBit, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 24 [onBit, onBit, onBit, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, onBit, onBit, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 26 [onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 27 [onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 28 [onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 29 [onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 31 [onBit, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 32 [off] []],
    [
    row 33 [onBit] []],
    [
    row 34 [] []],
    [
    row 35 [off, onBit] []],
    [
    row 36 [off, onBit] []]] := by rfl

theorem request_eq : request OgFormatValue.ifc OgFormatValue.own OgFormatValue.ph OgFormatValue.main_rows
    OgFormatValue.start OgFormatValue.result OgFormatValue.after := rfl

theorem verdict_type : validate11 OgFormatValue.g OgFormatValue.ifc OgFormatValue.own OgFormatValue.ph
    OgFormatValue.evidence 0 OgFormatValue.start OgFormatValue.main_rows OgFormatValue.result OgFormatValue.after = true :=
  OgFormatValue.verdict

end Core0.OgFormatValue.Contracts

namespace Core0.OgFormatValueBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFormatValueBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 15)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 8)),
    (.declare 2 9),
    (.perform (.touch 1) 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 11)),
    (.perform (.last 1) 12),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFormatValueBad.evidence = [
    [
    row 1 [off, hole, off, off] [],
    row 2 [off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, off, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 15 [] []]] := by rfl

theorem request_eq : request OgFormatValueBad.ifc OgFormatValueBad.own OgFormatValueBad.ph OgFormatValueBad.main_rows
    OgFormatValueBad.start OgFormatValueBad.result OgFormatValueBad.after := rfl

theorem verdict_type : validate11 OgFormatValueBad.g OgFormatValueBad.ifc OgFormatValueBad.own OgFormatValueBad.ph
    OgFormatValueBad.evidence 0 OgFormatValueBad.start OgFormatValueBad.main_rows OgFormatValueBad.result OgFormatValueBad.after = false :=
  OgFormatValueBad.verdict

end Core0.OgFormatValueBad.Contracts

namespace Core0.OgFrozenPush.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFrozenPush.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, unitT, (.record intT intT), intT]), 17),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT]), 33),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT]), 43),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT intT), intT, (.record intT intT)]), 53),
    ((OgSpec.descriptor [] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 72),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 73),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 74),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 75),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 76)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 8 15)),
    (.openRegion .block 9),
    (.declare 4 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 12)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 13)),
    (.fallTo 14),
    .continueLoop,
    (.fallTo 16),
    (.eval (.atom (.move (1, []))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 3 19),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 20)),
    (.declare 1 21),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 22)),
    (.openRegion (.iter 22 22) 23),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 24 31)),
    (.openRegion .block 25),
    (.declare 4 26),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 27)),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd])))) (.store (.Owner (4, [])) 28)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 29)),
    (.fallTo 30),
    .continueLoop,
    (.fallTo 32),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 34)] ++
    [
    (.declare 2 35),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 36)),
    (.declare 1 37),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 38)),
    (.declare 3 39),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 40)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 41)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.takeMove (3, []))]) (.ignore 42)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 44),
    (.declare 2 45),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 46)),
    (.declare 3 47),
    (.eval (.call 1 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 48)),
    (.declare 4 49),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 50)),
    (.declare 5 51)] ++
    [
    (.eval (.call 9 [(.takeExpr (.call 8 [(.takeExpr (.call 8 [(.takeExpr (.call 6 [(.lend (.Owner (2, [])))])), (.takeExpr (.call 6 [(.lend (.Owner (3, [])))]))])), (.takeExpr (.call 6 [(.lend (.Owner (4, [])))]))]))]) (.store (.Owner (5, [])) 52)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 56)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 57)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2 : Int)))]) (.ignore 58)),
    (.declare 1 59),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 60)),
    (.declare 2 61),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (4 : Int))))) (.store (.Owner (2, [])) 62)),
    (.declare 4 63),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 64)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (4, [.Fst])) 65)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (4, [.Snd])) 66)),
    (.eval (.call 10 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 67)),
    (.declare 3 68)] ++
    [
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 69)),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 70),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFrozenPush.evidence = [
    [
    row 1 [off, off, hole, off, off] [],
    row 2 [off, off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, hole, onBit, off] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 8 [off, onBit, hole, onBit, off] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 15 [off, onBit, hole, onBit, off] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 9 [off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 16 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 10 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 12 [off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 13 [off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 14 [off, onBit, hole, onBit, off] [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 17 [off, off, hole, (.record off off), off] [],
    row 18 [off, off, hole, (.record off off), off] [((.lOpen .block), [])],
    row 19 [off, off, hole, (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 20 [off, off, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 21 [off, off, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 22 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 23 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 24 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 31 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 25 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen .block), []), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 32 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 26 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 27 [off, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 28 [off, onBit, hole, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 29 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 30 [off, onBit, hole, (.record onBit onBit), off] [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]],
    [
    row 33 [off, off, off, off] [],
    row 34 [off, off, off, off] [((.lOpen .block), [])],
    row 35 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 36 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 37 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2)])],
    row 38 [off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2)])],
    row 39 [off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])],
    row 40 [off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])],
    row 41 [off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])],
    row 42 [off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])]],
    [
    row 43 [off, off, off, off, off, off] [],
    row 44 [off, off, off, off, off, off] [((.lOpen .block), [])],
    row 45 [off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 46 [off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 47 [off, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 48 [off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 49 [off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 50 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 51 [off, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 52 [off, off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 53 [off, off, (.record off off), off, (.record off off)] [],
    row 54 [off, off, (.record off off), off, (.record off off)] [((.lOpen .block), [])],
    row 55 [off, off, (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [onBit, off, (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 57 [onBit, off, (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 58 [onBit, off, (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 59 [onBit, off, (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, (.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 63 [onBit, onBit, (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, (.record onBit onBit), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, (.record onBit onBit), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, (.record onBit onBit), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [onBit, onBit, (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [onBit, onBit, (.record onBit onBit), off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [onBit, onBit, (.record onBit onBit), onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [onBit, onBit, (.record onBit onBit), onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 71 [] []],
    [
    row 72 [off] []],
    [
    row 73 [off, onBit] []],
    [
    row 74 [onBit, onBit] []],
    [
    row 75 [onBit] []],
    [
    row 76 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgFrozenPush.ifc OgFrozenPush.own OgFrozenPush.ph OgFrozenPush.main_rows
    OgFrozenPush.start OgFrozenPush.result OgFrozenPush.after := rfl

theorem verdict_type : validate11 OgFrozenPush.g OgFrozenPush.ifc OgFrozenPush.own OgFrozenPush.ph
    OgFrozenPush.evidence 0 OgFrozenPush.start OgFrozenPush.main_rows OgFrozenPush.result OgFrozenPush.after = true :=
  OgFrozenPush.verdict

end Core0.OgFrozenPush.Contracts

namespace Core0.OgFrozenPushBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgFrozenPushBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 23),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 24)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 7)),
    (.perform (.watch 2 (0, []) []) 8),
    (.openRegion (.iter 8 8) 9),
    (.perform (.touch 2) 10),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 11 18)),
    (.openRegion .block 12),
    (.declare 3 13),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 14)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 15)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 16)),
    (.fallTo 17)] ++
    [
    .continueLoop,
    (.perform (.last 2) 19),
    (.fallTo 20),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgFrozenPushBad.evidence = [
    [
    row 1 [off, hole, off, off] [],
    row 2 [off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 8 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 9 [onBit, hole, onBit, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 10 [onBit, hole, onBit, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 18 [onBit, hole, onBit, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 12 [onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 19 [onBit, hole, onBit, off] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 13 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 20 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 14 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 21 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 15 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 22 [] []],
    [
    row 23 [off, onBit] []],
    [
    row 24 [off] []]] := by rfl

theorem request_eq : request OgFrozenPushBad.ifc OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.main_rows
    OgFrozenPushBad.start OgFrozenPushBad.result OgFrozenPushBad.after := rfl

theorem verdict_type : validate11 OgFrozenPushBad.g OgFrozenPushBad.ifc OgFrozenPushBad.own OgFrozenPushBad.ph
    OgFrozenPushBad.evidence 0 OgFrozenPushBad.start OgFrozenPushBad.main_rows OgFrozenPushBad.result OgFrozenPushBad.after = false :=
  OgFrozenPushBad.verdict

end Core0.OgFrozenPushBad.Contracts
