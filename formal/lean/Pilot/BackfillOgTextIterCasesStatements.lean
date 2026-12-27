import Pilot.BackfillOgTextIterCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgTextIter.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTextIter.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, (.record intT intT))] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT]), 3),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, (.record intT intT), (.record intT intT), intT]), 39),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 83),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 84),
    ((OgSpec.descriptor [] (.owned intT) []), 85)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 1 [.Snd]),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 6)),
    (.declare 3 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 10)),
    (.borrow .Shared (.Via 0 []) 11),
    (.openRegion (.iter 11 11) 12),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 13 22)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 14)),
    (.openRegion .block 15),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.takeLiteral (.int (0 : Int)))]) (.test 16 19)),
    (.openRegion .block 17)] ++
    [
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 3 [(.lend (.Owner (2, [])))]))]) (.store (.Owner (1, [])) 18)),
    (.fallTo 19),
    (.fallTo 20),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 21)),
    .continueLoop,
    (.fallTo 23),
    (.endChild 24),
    (.fallTo 25),
    (.declare 4 26),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 27)),
    (.borrow .Shared (.Via 0 []) 28),
    (.openRegion (.iter 28 28) 29),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.test 30 35)),
    (.eval (.call 3 [(.lend (.Via 1 []))]) (.store (.Owner (4, [])) 31)),
    (.openRegion .block 32),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 3 [(.lend (.Owner (4, [])))]))]) (.store (.Owner (1, [])) 33)),
    (.fallTo 34)] ++
    [
    .continueLoop,
    (.fallTo 36),
    (.endChild 37),
    (.fallTo 38),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 40),
    (.declare 0 41),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 42)),
    (.declare 1 43),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 44)),
    (.perform (.watch 6 (0, []) []) 45),
    (.declare 2 46),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 47)),
    (.openRegion (.iter 47 47) 48),
    (.perform (.touch 6) 49),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 50 58)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 51))] ++
    [
    (.openRegion .block 52),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.takeLiteral (.int (0 : Int)))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 55)),
    (.fallTo 56),
    (.fallTo 57),
    .continueLoop,
    (.perform (.last 6) 59),
    (.fallTo 60),
    (.declare 3 61),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (3, [])) 62)),
    (.declare 4 63),
    (.eval (.atom (.lit (.record (.int (3 : Int)) (.int (4 : Int))))) (.store (.Owner (4, [])) 64)),
    (.perform (.watch 7 (0, []) []) 65),
    (.declare 5 66),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 67)),
    (.openRegion (.iter 67 67) 68)] ++
    [
    (.perform (.touch 7) 69),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 70 78)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (5, [])) 71)),
    (.openRegion .block 72),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.bindView 73)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 74),
    (.endChild 75),
    (.fallTo 76),
    (.fallTo 77),
    .continueLoop,
    (.perform (.last 7) 79),
    (.fallTo 80),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 81)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 82),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTextIter.evidence = [
    [
    row 1 [(.record off off), (.record off off)] [],
    row 2 [(.record off off), (.record off off)] [((.lOpen .block), [])]],
    [
    row 3 [off, off, off, off, off] [],
    row 4 [off, off, off, off, off] [((.lOpen .block), [])],
    row 5 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 8 [off, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])],
    row 9 [off, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 10 [off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 11 [off, onBit, onBit, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 12 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 13 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 22 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 14 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 23 [off, onBit, onBit, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 15 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 24 [off, onBit, onBit, onBit, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 16 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 19 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 25 [off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 17 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 20 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 26 [off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 18 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 21 [off, onBit, onBit, onBit, off] [((.lOpen (.iter 11 11)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 27 [off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 28 [off, onBit, onBit, onBit, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 29 [off, onBit, onBit, onBit, onBit] [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 30 [off, onBit, onBit, onBit, onBit] [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 35 [off, onBit, onBit, onBit, onBit] [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 31 [off, onBit, onBit, onBit, onBit] [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]] ++
    [
    row 36 [off, onBit, onBit, onBit, onBit] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 32 [off, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 37 [off, onBit, onBit, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 33 [off, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 38 [off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])],
    row 34 [off, onBit, onBit, onBit, onBit] [((.lOpen (.iter 28 28)), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 3), (.retireLocal 1)])]],
    [
    row 39 [off, off, off, (.record off off), (.record off off), off] [],
    row 40 [off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 41 [off, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 42 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [onBit, off, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 46 [onBit, onBit, off, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 47 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 48 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), [])] ++
    [
    row 49 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 50 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 58 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 51 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 59 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 60 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 56 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 61 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 54 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 57 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 62 [onBit, onBit, onBit, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, onBit, (.record off off), (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 47 47)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (0, []))))], [(6, [])]), []),
    row 63 [onBit, onBit, onBit, (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 66 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 67 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 68 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])] ++
    [
    row 69 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 70 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 78 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 71 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 79 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 72 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 80 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 73 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (3, [.Fst])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 73 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (3, [.Snd])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 73 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (4, [.Fst])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])] ++
    [
    row 73 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (4, [.Snd])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 81 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 74 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (3, [.Fst])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 74 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (3, [.Snd])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 74 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (4, [.Fst])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 74 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lChild .Shared (.loc (4, [.Snd])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (3, []))), (.Shared, (.loc (4, [])))]), []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 82 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [(.lHidden, []), ((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 76 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), []),
    row 77 [onBit, onBit, onBit, (.record onBit onBit), (.record onBit onBit), onBit] [((.lOpen (.iter 67 67)), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (0, []))))], [(7, [])]), [])],
    [
    row 83 [off] []],
    [
    row 84 [off, onBit] []],
    [
    row 85 [] []]] := by rfl

theorem request_eq : request OgTextIter.ifc OgTextIter.own OgTextIter.ph OgTextIter.main_rows
    OgTextIter.start OgTextIter.result OgTextIter.after := rfl

theorem verdict_type : validate11 OgTextIter.g OgTextIter.ifc OgTextIter.own OgTextIter.ph
    OgTextIter.evidence 0 OgTextIter.start OgTextIter.main_rows OgTextIter.result OgTextIter.after = true :=
  OgTextIter.verdict

end Core0.OgTextIter.Contracts

namespace Core0.OgTextIterBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTextIterBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 27)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.perform (.watch 2 (0, []) []) 5),
    (.declare 1 6),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 7)),
    (.openRegion (.iter 7 7) 8),
    (.perform (.touch 2) 9),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 10 20)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 11)),
    (.openRegion .block 12),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0 : Int)))]) (.test 13 18)),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.atom (.lit (.int (120 : Int)))) (.store (.Owner (2, [])) 16)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.lend (.Owner (2, [])))]) (.ignore 17))] ++
    [
    (.fallTo 18),
    (.fallTo 19),
    .continueLoop,
    (.perform (.last 2) 21),
    (.fallTo 22),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 23),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTextIterBad.evidence = [
    [
    row 1 [off, off, off] [],
    row 2 [off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 6 [onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 7 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 8 [onBit, onBit, off] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 9 [onBit, onBit, off] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 10 [onBit, onBit, off] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 20 [onBit, onBit, off] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 11 [onBit, onBit, off] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 21 [onBit, onBit, off] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 22 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 18 [onBit, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 23 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 19 [onBit, onBit, off] [((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 15 [onBit, onBit, off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 16 [onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), []), ((.lOpen (.iter 7 7)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 24 [] []],
    [
    row 25 [off] []],
    [
    row 26 [off, onBit] []],
    [
    row 27 [off, off] []]] := by rfl

theorem request_eq : request OgTextIterBad.ifc OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.main_rows
    OgTextIterBad.start OgTextIterBad.result OgTextIterBad.after := rfl

theorem verdict_type : validate11 OgTextIterBad.g OgTextIterBad.ifc OgTextIterBad.own OgTextIterBad.ph
    OgTextIterBad.evidence 0 OgTextIterBad.start OgTextIterBad.main_rows OgTextIterBad.result OgTextIterBad.after = false :=
  OgTextIterBad.verdict

end Core0.OgTextIterBad.Contracts

namespace Core0.OgUnusedBinding.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgUnusedBinding.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record unitT (.record intT intT))))] (.owned (.record intT (.record unitT (.record intT intT)))) [(.record intT (.record unitT (.record intT intT)))]), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record unitT (.record intT intT))), unitT, (.record intT (.record unitT (.record intT intT))), unitT]), 9),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record (.record intT intT) (.record (.record intT intT) (.record intT intT)))), unitT, unitT, unitT, unitT, (.record intT (.record (.record intT intT) (.record (.record intT intT) (.record intT intT)))), (.record intT (.record (.record intT intT) (.record (.record intT intT) (.record intT intT))))]), 55),
    ((OgSpec.descriptor [] (.owned unitT) []), 116),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 120),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record unitT (.record intT intT)))), (.byTake, (.record intT (.record unitT (.record intT intT))))] (.owned (.record intT (.record unitT (.record intT intT)))) []), 121),
    ((OgSpec.descriptor [] (.owned intT) []), 122),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 123),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) []), 124),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) (.record (.record intT intT) (.record intT intT)))))] (.owned intT) []), 125)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (0 : Int)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))]) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 0 11),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 12)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 13)),
    (.declare 1 14),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (1, [])) 15)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 16)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Snd])) 17))] ++
    [
    (.eval (.call 9 [(.lend (.Owner (1, [])))]) (.test 18 46)),
    (.openRegion .block 19),
    (.perform (.watch 5 (1, [.Snd, .Snd]) [.Fst]) 20),
    (.perform (.watch 6 (1, [.Snd, .Snd]) [.Snd]) 21),
    (.eval (.call 0 [(.lend (.Owner (1, [.Snd, .Snd])))]) (.test 22 43)),
    (.perform (.last 5) 23),
    (.perform (.last 6) 24),
    (.openRegion .block 25),
    (.declare 3 26),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 27)),
    (.eval (.call 9 [(.lend (.Owner (3, [])))]) (.test 28 37)),
    (.openRegion .block 29),
    (.perform (.watch 7 (3, [.Snd, .Snd]) [.Fst]) 30),
    (.perform (.watch 8 (3, [.Snd, .Snd]) [.Snd]) 31),
    (.perform (.touch 7) 32),
    (.perform (.last 7) 33),
    (.perform (.last 8) 34)] ++
    [
    (.perform (.last 7) 35),
    (.perform (.last 8) 36),
    (.fallTo 37),
    (.perform (.last 7) 38),
    (.perform (.last 8) 39),
    (.fallTo 40),
    (.perform (.last 5) 41),
    (.perform (.last 6) 42),
    (.fallTo 46),
    (.perform (.last 5) 44),
    (.perform (.last 6) 45),
    (.fallTo 46),
    (.perform (.last 5) 47),
    (.perform (.last 6) 48),
    (.perform (.last 7) 49),
    (.perform (.last 8) 50),
    (.perform (.last 5) 51)] ++
    [
    (.perform (.last 6) 52),
    (.perform (.last 7) 53),
    (.perform (.last 8) 54),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 56),
    (.declare 0 57),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (0, [])) 58)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd, .Fst, .Fst])) 59)),
    (.eval (.call 7 []) (.store (.Owner (0, [.Snd, .Fst, .Snd])) 60)),
    (.eval (.call 10 [(.lend (.Owner (0, [])))]) (.test 61 76)),
    (.openRegion .block 62),
    (.perform (.watch 5 (0, [.Snd, .Fst]) [.Fst]) 63),
    (.perform (.watch 6 (0, [.Snd, .Fst]) [.Snd]) 64),
    (.perform (.last 5) 65),
    (.perform (.last 6) 66),
    (.declare 5 67),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (5, [])) 68))] ++
    [
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (5, [.Snd, .Snd, .Fst, .Fst])) 69)),
    (.eval (.call 7 []) (.store (.Owner (5, [.Snd, .Snd, .Fst, .Snd])) 70)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (5, [.Snd, .Snd, .Snd, .Fst])) 71)),
    (.eval (.call 7 []) (.store (.Owner (5, [.Snd, .Snd, .Snd, .Snd])) 72)),
    (.eval (.atom (.move (5, []))) (.store (.Owner (0, [])) 73)),
    (.perform (.last 5) 74),
    (.perform (.last 6) 75),
    (.fallTo 91),
    (.openRegion .block 77),
    (.perform (.watch 7 (0, [.Snd, .Snd, .Fst]) [.Fst]) 78),
    (.perform (.watch 8 (0, [.Snd, .Snd, .Fst]) [.Snd]) 79),
    (.perform (.watch 9 (0, [.Snd, .Snd, .Snd]) [.Fst]) 80),
    (.perform (.watch 10 (0, [.Snd, .Snd, .Snd]) [.Snd]) 81),
    (.perform (.last 9) 82),
    (.perform (.last 10) 83),
    (.perform (.touch 7) 84),
    (.perform (.last 7) 85)] ++
    [
    (.perform (.last 8) 86),
    (.perform (.last 7) 87),
    (.perform (.last 8) 88),
    (.perform (.last 9) 89),
    (.perform (.last 10) 90),
    (.fallTo 91),
    (.perform (.last 7) 92),
    (.perform (.last 8) 93),
    (.eval (.call 10 [(.lend (.Owner (0, [])))]) (.test 94 107)),
    (.openRegion .block 95),
    (.perform (.watch 11 (0, [.Snd, .Snd, .Fst]) [.Fst]) 96),
    (.perform (.watch 12 (0, [.Snd, .Snd, .Fst]) [.Snd]) 97),
    (.perform (.last 11) 98),
    (.perform (.last 12) 99),
    (.declare 6 100),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (6, [])) 101)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (6, [.Snd, .Fst, .Fst])) 102))] ++
    [
    (.eval (.call 7 []) (.store (.Owner (6, [.Snd, .Fst, .Snd])) 103)),
    (.eval (.atom (.move (6, []))) (.store (.Owner (0, [])) 104)),
    (.perform (.last 11) 105),
    (.perform (.last 12) 106),
    (.fallTo 107),
    (.perform (.last 5) 108),
    (.perform (.last 6) 109),
    (.perform (.last 7) 110),
    (.perform (.last 8) 111),
    (.perform (.last 9) 112),
    (.perform (.last 10) 113),
    (.perform (.last 11) 114),
    (.perform (.last 12) 115),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 117),
    (.eval (.call 2 []) (.ignore 118)),
    (.eval (.call 3 []) (.ignore 119))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgUnusedBinding.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off (.record hole (.record off off))), (.record off (.record hole (.record off off)))] [],
    row 6 [(.record off (.record hole (.record off off))), (.record off (.record hole (.record off off)))] [((.lOpen .block), [])],
    row 7 [(.record off (.record hole (.record off off))), (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [(.record off (.record hole (.record off off))), (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 9 [off, (.record off (.record hole (.record off off))), hole, (.record off (.record hole (.record off off))), hole] [],
    row 10 [off, (.record off (.record hole (.record off off))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [])],
    row 11 [off, (.record off (.record hole (.record off off))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [onBit, (.record off (.record hole (.record off off))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [onBit, (.record off (.record hole (.record off off))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [onBit, (.record off (.record hole (.record off off))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 15 [onBit, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [onBit, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 18 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 46 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 19 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 47 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 20 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(5, (.loan (.loc (1, [.Snd, .Snd]))))], [(5, [.Fst])]), []),
    row 48 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 21 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(5, (.loan (.loc (1, [.Snd, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), []),
    row 49 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 22 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(5, (.loan (.loc (1, [.Snd, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), []),
    row 43 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(5, (.loan (.loc (1, [.Snd, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), []),
    row 50 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 23 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd])]), []),
    row 44 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (1, [.Snd, .Snd]))))], [(6, [.Snd])]), []),
    row 51 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 24 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 45 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 52 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 25 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 53 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 54 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 27 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 28 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 37 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 29 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 38 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 30 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (3, [.Snd, .Snd]))))], [(7, [.Fst])]), []),
    row 39 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (3, [.Snd, .Snd])))), (8, (.loan (.loc (3, [.Snd, .Snd]))))], [(8, [.Snd]), (7, [.Fst])]), []),
    row 40 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (3, [.Snd, .Snd])))), (8, (.loan (.loc (3, [.Snd, .Snd]))))], [(8, [.Snd]), (7, [.Fst])]), [])] ++
    [
    row 41 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (3, [.Snd, .Snd]))))], [(8, [.Snd])]), []),
    row 42 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 35 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 36 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 55 [(.record off (.record (.record off off) (.record (.record off off) (.record off off)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [],
    row 56 [(.record off (.record (.record off off) (.record (.record off off) (.record off off)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [])],
    row 57 [(.record off (.record (.record off off) (.record (.record off off) (.record off off)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 58 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 59 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 60 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 61 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 76 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 62 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 77 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 63 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(5, (.loan (.loc (0, [.Snd, .Fst]))))], [(5, [.Fst])]), []),
    row 78 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(7, [.Fst])]), []),
    row 64 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(5, (.loan (.loc (0, [.Snd, .Fst])))), (6, (.loan (.loc (0, [.Snd, .Fst]))))], [(6, [.Snd]), (5, [.Fst])]), []),
    row 79 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd]), (7, [.Fst])]), []),
    row 65 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(6, (.loan (.loc (0, [.Snd, .Fst]))))], [(6, [.Snd])]), []),
    row 80 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(9, [.Fst]), (8, [.Snd]), (7, [.Fst])]), []),
    row 66 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 81 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Snd])))), (10, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(10, [.Snd]), (9, [.Fst]), (8, [.Snd]), (7, [.Fst])]), []),
    row 67 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 82 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (10, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(10, [.Snd]), (8, [.Snd]), (7, [.Fst])]), [])] ++
    [
    row 68 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 83 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd]), (7, [.Fst])]), []),
    row 69 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 84 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd]), (7, [.Fst])]), []),
    row 70 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 85 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(8, [.Snd])]), []),
    row 71 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 86 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 72 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 87 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 73 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 88 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 74 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 89 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 75 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 90 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 91 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 92 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 93 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 94 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 107 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 95 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 108 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 96 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(11, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(11, [.Fst])]), []),
    row 109 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 97 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(11, (.loan (.loc (0, [.Snd, .Snd, .Fst])))), (12, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(12, [.Snd]), (11, [.Fst])]), []),
    row 110 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 98 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(12, (.loan (.loc (0, [.Snd, .Snd, .Fst]))))], [(12, [.Snd])]), []),
    row 111 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 99 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 112 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 100 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 113 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 101 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 114 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 102 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 115 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 103 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 104 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])],
    row 105 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 106 [(.record onBit (.record (.record onBit onBit) (.record (.record onBit onBit) (.record onBit onBit)))), hole, hole, hole, hole, (.record off (.record (.record off off) (.record (.record off off) (.record off off)))), (.record off (.record (.record off off) (.record (.record off off) (.record off off))))] [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 116 [] [],
    row 117 [] [((.lOpen .block), [])],
    row 118 [] [((.lOpen .block), [])],
    row 119 [] [((.lOpen .block), [])]],
    [
    row 120 [off, onBit] []],
    [
    row 121 [(.record off (.record hole (.record off off))), (.record onBit (.record (.unit true) (.record onBit onBit)))] []],
    [
    row 122 [] []],
    [
    row 123 [off, onBit] []],
    [
    row 124 [(.record off (.record hole (.record off off)))] []],
    [
    row 125 [(.record off (.record (.record off off) (.record (.record off off) (.record off off))))] []]] := by rfl

theorem request_eq : request OgUnusedBinding.ifc OgUnusedBinding.own OgUnusedBinding.ph OgUnusedBinding.main_rows
    OgUnusedBinding.start OgUnusedBinding.result OgUnusedBinding.after := rfl

theorem verdict_type : validate11 OgUnusedBinding.g OgUnusedBinding.ifc OgUnusedBinding.own OgUnusedBinding.ph
    OgUnusedBinding.evidence 0 OgUnusedBinding.start OgUnusedBinding.main_rows OgUnusedBinding.result OgUnusedBinding.after = true :=
  OgUnusedBinding.verdict

end Core0.OgUnusedBinding.Contracts

namespace Core0.OgUnusedBindingBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgUnusedBindingBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record unitT (.record intT intT))), unitT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 35),
    ((OgSpec.descriptor [] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) []), 38)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (0 : Int)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 8)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 9)),
    (.declare 1 10),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 12)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Snd])) 13)),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.test 14 30)),
    (.openRegion .block 15),
    (.perform (.watch 3 (1, [.Snd, .Snd]) [.Fst]) 16),
    (.perform (.watch 4 (1, [.Snd, .Snd]) [.Snd]) 17)] ++
    [
    (.eval (.call 0 [(.lend (.Owner (1, [.Snd, .Snd])))]) (.test 18 27)),
    (.openRegion .block 19),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (1, [])) 20)),
    (.perform (.touch 3) 21),
    (.perform (.last 3) 22),
    (.perform (.last 4) 23),
    (.fallTo 24),
    (.perform (.last 3) 25),
    (.perform (.last 4) 26),
    (.fallTo 30),
    (.perform (.last 3) 28),
    (.perform (.last 4) 29),
    (.fallTo 30),
    (.perform (.last 3) 31),
    (.perform (.last 4) 32),
    (.perform (.last 3) 33),
    (.perform (.last 4) 34)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgUnusedBindingBad.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, (.record off (.record hole (.record off off))), hole] [],
    row 6 [off, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [])],
    row 7 [off, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [onBit, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [onBit, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, (.record off (.record hole (.record off off))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 11 [onBit, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [onBit, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 30 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 15 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 16 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, [.Snd, .Snd]))))], [(3, [.Fst])]), []),
    row 32 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), []),
    row 33 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 18 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), []),
    row 27 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), []),
    row 34 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 19 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, [.Snd, .Snd])))), (4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd]), (3, [.Fst])]), []),
    row 28 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (1, [.Snd, .Snd]))))], [(4, [.Snd])]), []),
    row 29 [off, (.record onBit (.record (.unit true) (.record onBit onBit))), hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 35 [off, onBit] []],
    [
    row 36 [] []],
    [
    row 37 [off, onBit] []],
    [
    row 38 [(.record off (.record hole (.record off off)))] []]] := by rfl

theorem request_eq : request OgUnusedBindingBad.ifc OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.main_rows
    OgUnusedBindingBad.start OgUnusedBindingBad.result OgUnusedBindingBad.after := rfl

theorem verdict_type : validate11 OgUnusedBindingBad.g OgUnusedBindingBad.ifc OgUnusedBindingBad.own OgUnusedBindingBad.ph
    OgUnusedBindingBad.evidence 0 OgUnusedBindingBad.start OgUnusedBindingBad.main_rows OgUnusedBindingBad.result OgUnusedBindingBad.after = false :=
  OgUnusedBindingBad.verdict

end Core0.OgUnusedBindingBad.Contracts
