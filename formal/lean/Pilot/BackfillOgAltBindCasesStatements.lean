import Pilot.BackfillOgAltBindCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgAltBind.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgAltBind.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT (.record intT intT)) intT))))] (.owned intT) [unitT, intT]), 5),
    ((OgSpec.descriptor [] (.owned intT) [intT, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT (.record intT intT)) intT))), intT, unitT]), 19),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT (.record intT intT)) intT)))]), 58),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 70),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT (.record intT intT)) intT))))] (.owned intT) []), 72),
    ((OgSpec.descriptor [] (.owned intT) []), 73),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 74),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 75)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.lend (.Via 0 [.Snd]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 8 11)),
    (.openRegion .block 9),
    (.eval (.call 5 [(.takeExpr (.call 0 [(.lend (.Via 0 [.Snd, .Fst, .Fst]))])), (.takeExpr (.call 4 [(.lend (.Via 0 [.Snd, .Fst, .Fst, .Fst]))]))]) (.store (.Owner (2, [])) 10)),
    (.fallTo 18),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 12 15)),
    (.openRegion .block 13),
    (.eval (.call 5 [(.takeExpr (.call 0 [(.lend (.Via 0 [.Snd, .Snd, .Fst, .Snd]))])), (.takeExpr (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Fst, .Snd, .Fst]))]))]) (.store (.Owner (2, [])) 14)),
    (.fallTo 18),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 17))] ++
    [
    (.fallTo 18),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 22)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 23)),
    (.declare 1 24),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (0 : Int))))))) (.store (.Owner (1, [])) 25)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Fst])) 26)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Fst])) 27)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Snd])) 28)),
    (.declare 2 29),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 30)),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 31 33)),
    (.openRegion .block 32),
    (.fallTo 52),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 34 43))] ++
    [
    (.openRegion .block 35),
    (.perform (.watch 4 (1, [.Snd, .Fst, .Fst]) [.Fst]) 36),
    (.perform (.watch 5 (1, [.Snd, .Fst, .Fst]) [.Snd]) 37),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Owner (1, [.Snd, .Fst, .Fst])))]))]) (.store (.Owner (2, [])) 38)),
    (.perform (.last 4) 39),
    (.perform (.last 5) 40),
    (.perform (.last 4) 41),
    (.perform (.last 5) 42),
    (.fallTo 52),
    (.openRegion .block 44),
    (.perform (.watch 6 (1, [.Snd, .Snd, .Fst, .Snd]) [.Fst]) 45),
    (.perform (.watch 7 (1, [.Snd, .Snd, .Fst, .Snd]) [.Snd]) 46),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 0 [(.lend (.Owner (1, [.Snd, .Snd, .Fst, .Snd])))]))]) (.store (.Owner (2, [])) 47)),
    (.perform (.last 6) 48),
    (.perform (.last 7) 49),
    (.perform (.last 6) 50),
    (.perform (.last 7) 51)] ++
    [
    (.fallTo 52),
    (.perform (.last 6) 53),
    (.perform (.last 7) 54),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (1 : Int))))))) (.store (.Owner (1, [])) 55)),
    (.perform (.last 6) 56),
    (.perform (.last 7) 57),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 59),
    (.declare 0 60),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 61)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 62)),
    (.declare 1 63),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (0 : Int))))))) (.store (.Owner (1, [])) 64)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Snd, .Fst, .Fst, .Fst])) 65)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Fst, .Fst, .Snd])) 66)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd, .Fst, .Snd])) 67)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.ignore 68))] ++
    [
    (.eval (.call 2 []) (.ignore 69)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgAltBind.evidence = [
    [
    row 1 [(.record off off), off] [],
    row 2 [(.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [],
    row 6 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [])],
    row 7 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 11 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 12 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 15 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 13 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 16 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 18 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 14 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 17 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 19 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), off, hole] [],
    row 20 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), off, hole] [((.lOpen .block), [])],
    row 21 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), off, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 25 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 26 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 27 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 28 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), off, hole] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 29 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), off, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 31 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 32 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 53 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(4, [.Fst])]), []),
    row 45 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(6, [.Fst])]), []),
    row 54 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (1, [.Snd, .Fst, .Fst])))), (5, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(5, [.Snd]), (4, [.Fst])]), []),
    row 46 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd])))), (7, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(7, [.Snd]), (6, [.Fst])]), []),
    row 55 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (1, [.Snd, .Fst, .Fst])))), (5, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(5, [.Snd]), (4, [.Fst])]), []),
    row 47 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd])))), (7, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(7, [.Snd]), (6, [.Fst])]), []),
    row 56 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 39 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(5, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(5, [.Snd])]), []),
    row 48 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(7, [.Snd])]), []),
    row 57 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), onBit, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 58 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] [],
    row 59 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] [((.lOpen .block), [])],
    row 60 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 61 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 62 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 63 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 66 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 67 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 68 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 69 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 70 [off] []],
    [
    row 71 [onBit, onBit] []],
    [
    row 72 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] []],
    [
    row 73 [] []],
    [
    row 74 [off, onBit] []],
    [
    row 75 [off, onBit] []]] := by rfl

theorem request_eq : request OgAltBind.ifc OgAltBind.own OgAltBind.ph OgAltBind.main_rows
    OgAltBind.start OgAltBind.result OgAltBind.after := rfl

theorem verdict_type : validate11 OgAltBind.g OgAltBind.ifc OgAltBind.own OgAltBind.ph
    OgAltBind.evidence 0 OgAltBind.start OgAltBind.main_rows OgAltBind.result OgAltBind.after = true :=
  OgAltBind.verdict

end Core0.OgAltBind.Contracts

namespace Core0.OgAltBindBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgAltBindBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned intT) [intT, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT (.record intT intT)) intT))), unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) []), 39),
    ((OgSpec.descriptor [] (.owned intT) []), 42),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 43),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 44),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record (.record intT intT) intT) (.record (.record intT (.record intT intT)) intT))))] (.owned intT) []), 45)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1 : Int)))]) (.ignore 5)),
    (.declare 1 6),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (0 : Int))))))) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Fst])) 8)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Fst])) 9)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Snd])) 10)),
    (.declare 3 11),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.test 12 22)),
    (.openRegion .block 13),
    (.perform (.watch 3 (1, [.Snd, .Fst, .Fst]) [.Fst]) 14),
    (.perform (.watch 4 (1, [.Snd, .Fst, .Fst]) [.Snd]) 15),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (1 : Int))))))) (.store (.Owner (1, [])) 16)),
    (.eval (.call 4 [(.lend (.Owner (1, [.Snd, .Fst, .Fst, .Snd])))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.perform (.last 3) 18),
    (.perform (.last 4) 19),
    (.perform (.last 3) 20),
    (.perform (.last 4) 21),
    (.fallTo 36),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.test 23 33)),
    (.openRegion .block 24),
    (.perform (.watch 5 (1, [.Snd, .Snd, .Fst, .Snd]) [.Fst]) 25),
    (.perform (.watch 6 (1, [.Snd, .Snd, .Fst, .Snd]) [.Snd]) 26),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (1 : Int))))))) (.store (.Owner (1, [])) 27)),
    (.eval (.call 4 [(.lend (.Owner (1, [.Snd, .Snd, .Fst, .Snd, .Snd])))]) (.store (.Owner (3, [])) 28)),
    (.perform (.last 5) 29),
    (.perform (.last 6) 30),
    (.perform (.last 5) 31),
    (.perform (.last 6) 32),
    (.fallTo 36),
    (.openRegion .block 34)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 35)),
    (.fallTo 36),
    (.perform (.last 5) 37),
    (.perform (.last 6) 38),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 40),
    (.eval (.call 0 []) (.ignore 41)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgAltBindBad.evidence = [
    [
    row 1 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [],
    row 2 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, (.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off))), hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [onBit, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 12 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 22 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 13 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 23 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 14 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(3, [.Fst])]), []),
    row 24 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 15 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])] (([(3, (.loan (.loc (1, [.Snd, .Fst, .Fst])))), (4, (.loan (.loc (1, [.Snd, .Fst, .Fst]))))], [(4, [.Snd]), (3, [.Fst])]), [])] ++
    [
    row 25 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])] (([(5, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(5, [.Fst])]), []),
    row 35 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 26 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])] (([(5, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd])))), (6, (.loan (.loc (1, [.Snd, .Snd, .Fst, .Snd]))))], [(6, [.Snd]), (5, [.Fst])]), []),
    row 36 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [off, (.record onBit (.record (.record (.record onBit onBit) onBit) (.record (.record onBit (.record onBit onBit)) onBit))), hole, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 39 [] [],
    row 40 [] [((.lOpen .block), [])],
    row 41 [] [((.lOpen .block), [])]],
    [
    row 42 [] []],
    [
    row 43 [off, onBit] []],
    [
    row 44 [off] []],
    [
    row 45 [(.record off (.record (.record (.record off off) off) (.record (.record off (.record off off)) off)))] []]] := by rfl

theorem request_eq : request OgAltBindBad.ifc OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.main_rows
    OgAltBindBad.start OgAltBindBad.result OgAltBindBad.after := rfl

theorem verdict_type : validate11 OgAltBindBad.g OgAltBindBad.ifc OgAltBindBad.own OgAltBindBad.ph
    OgAltBindBad.evidence 0 OgAltBindBad.start OgAltBindBad.main_rows OgAltBindBad.result OgAltBindBad.after = false :=
  OgAltBindBad.verdict

end Core0.OgAltBindBad.Contracts

namespace Core0.OgApartView.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgApartView.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT unitT))) [intT, (.record intT (.record intT unitT)), (.record intT (.record intT unitT))]), 1),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 14),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, (.record intT (.record intT unitT))), (.byBorrow, intT)] (.owned unitT) [(.record intT (.record intT unitT)), unitT, unitT, unitT, intT, intT, (.record intT (.record intT unitT)), intT, intT]), 17),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record intT unitT)), intT, intT, intT]), 61),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 76),
    ((OgSpec.descriptor [] (.owned intT) []), 77),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 78),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 79),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 80),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 81)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 3 11)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 10)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 12),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (3, [])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeExpr (.call 8 [(.takeExpr (.call 7 [(.lend (.Via 1 []))]))]))]) (.store (.Via 0 []) 16)),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 7 19),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (7, [])) 20)),
    (.declare 3 21),
    (.eval (.call 0 [(.lend (.Via 2 []))]) (.store (.Owner (3, [])) 22)),
    (.eval (.call 9 [(.lend (.Owner (3, [])))]) (.test 23 32)),
    (.openRegion .block 24),
    (.perform (.watch 7 (3, [.Snd, .Fst]) []) 25),
    (.declare 8 26),
    (.perform (.touch 7) 27),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (8, [])) 28)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (8, [])))]) (.ignore 29)),
    (.perform (.last 7) 30),
    (.perform (.last 7) 31),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (7, [])))]) (.ignore 34))] ++
    [
    (.fallTo 35),
    (.perform (.last 7) 36),
    (.declare 9 37),
    (.eval (.call 0 [(.lend (.Via 2 []))]) (.store (.Owner (9, [])) 38)),
    (.eval (.call 9 [(.lend (.Owner (9, [])))]) (.test 39 48)),
    (.openRegion .block 40),
    (.perform (.watch 8 (9, [.Snd, .Fst]) []) 41),
    (.declare 10 42),
    (.perform (.touch 8) 43),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (10, [])) 44)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (10, [])))]) (.ignore 45)),
    (.perform (.last 8) 46),
    (.perform (.last 8) 47),
    (.fallTo 48),
    (.perform (.last 8) 49),
    (.eval (.call 9 [(.lend (.Via 1 []))]) (.test 50 56)),
    (.openRegion .block 51)] ++
    [
    (.declare 11 52),
    (.perform (.inspect (.copyInt (.Via 1 [.Snd, .Fst]))) 53),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (11, [])) 54)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (11, [])))]) (.ignore 55)),
    (.fallTo 58),
    (.openRegion .block 57),
    (.fallTo 58),
    (.perform (.last 7) 59),
    (.perform (.last 8) 60),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 62),
    (.declare 0 63),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 64)),
    (.declare 1 65),
    (.declare 2 66),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 67)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 68))] ++
    [
    (.declare 3 69),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 70)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (3, [])))]) (.ignore 71)),
    (.declare 4 72),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 73)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 74)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 75),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgApartView.evidence = [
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
    row 14 [off, off] [],
    row 15 [off, off] [((.lOpen .block), [])],
    row 16 [off, off] [((.lOpen .block), [])]],
    [
    row 17 [off, (.record off (.record off hole)), off, (.record off (.record off hole)), hole, hole, hole, off, off, (.record off (.record off hole)), off, off] [],
    row 18 [off, (.record off (.record off hole)), off, (.record off (.record off hole)), hole, hole, hole, off, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [])],
    row 19 [off, (.record off (.record off hole)), off, (.record off (.record off hole)), hole, hole, hole, off, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 20 [off, (.record off (.record off hole)), off, (.record off (.record off hole)), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 21 [off, (.record off (.record off hole)), off, (.record off (.record off hole)), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 22 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 23 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 32 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 24 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 33 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])]] ++
    [
    row 25 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])] (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), []),
    row 34 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 26 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])] (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), []),
    row 35 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 27 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])] (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), []),
    row 36 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 28 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, onBit, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])] (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), []),
    row 37 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 29 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, onBit, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])] (([(7, (.loan (.loc (3, [.Snd, .Fst]))))], [(7, [])]), []),
    row 38 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]] ++
    [
    row 30 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, onBit, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 39 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 48 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 31 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, onBit, (.record off (.record off hole)), off, off] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 7)])],
    row 40 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 49 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 41 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])] (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), []),
    row 50 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 56 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 42 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])] (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), [])] ++
    [
    row 51 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 57 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 43 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])] (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), []),
    row 52 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 58 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 44 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), onBit, off] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])] (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), []),
    row 53 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 59 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 45 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), onBit, off] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])] (([(8, (.loan (.loc (9, [.Snd, .Fst]))))], [(8, [])]), []),
    row 54 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, onBit] [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]] ++
    [
    row 60 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 46 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), onBit, off] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 55 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), off, onBit] [((.lOpen .block), [(.retireLocal 11)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])],
    row 47 [off, (.record off (.record off hole)), off, (.record onBit (.record onBit (.unit true))), hole, hole, hole, onBit, off, (.record onBit (.record onBit (.unit true))), onBit, off] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7)])]],
    [
    row 61 [off, (.record off (.record off hole)), off, off, off] [],
    row 62 [off, (.record off (.record off hole)), off, off, off] [((.lOpen .block), [])],
    row 63 [off, (.record off (.record off hole)), off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 64 [onBit, (.record off (.record off hole)), off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 65 [onBit, (.record off (.record off hole)), off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, (.record off (.record off hole)), off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [onBit, (.record off (.record off hole)), onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [onBit, (.record onBit (.record onBit (.unit true))), onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [onBit, (.record onBit (.record onBit (.unit true))), onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [onBit, (.record onBit (.record onBit (.unit true))), onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 71 [onBit, (.record onBit (.record onBit (.unit true))), onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 72 [onBit, (.record onBit (.record onBit (.unit true))), onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 73 [onBit, (.record onBit (.record onBit (.unit true))), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 74 [onBit, (.record onBit (.record onBit (.unit true))), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [onBit, (.record onBit (.record onBit (.unit true))), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 76 [off, onBit] []],
    [
    row 77 [] []],
    [
    row 78 [off] []],
    [
    row 79 [off] []],
    [
    row 80 [onBit] []],
    [
    row 81 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgApartView.ifc OgApartView.own OgApartView.ph OgApartView.main_rows
    OgApartView.start OgApartView.result OgApartView.after := rfl

theorem verdict_type : validate11 OgApartView.g OgApartView.ifc OgApartView.own OgApartView.ph
    OgApartView.evidence 0 OgApartView.start OgApartView.main_rows OgApartView.result OgApartView.after = true :=
  OgApartView.verdict

end Core0.OgApartView.Contracts

namespace Core0.OgApartViewBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgApartViewBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record intT unitT))) [intT, (.record intT (.record intT unitT)), (.record intT (.record intT unitT))]), 1),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 14),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) [(.record intT (.record intT unitT)), unitT, intT]), 17),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 36),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 44),
    ((OgSpec.descriptor [] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 47),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 49)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 3 11)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 10)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 12),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (3, [])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeExpr (.call 8 [(.takeExpr (.call 7 [(.lend (.Via 1 []))]))]))]) (.store (.Via 0 []) 16)),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 2 19),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.store (.Owner (2, [])) 20)),
    (.eval (.call 9 [(.lend (.Owner (2, [])))]) (.test 21 31)),
    (.openRegion .block 22),
    (.perform (.watch 4 (2, [.Snd, .Fst]) []) 23),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (2, [])) 24)),
    (.declare 4 25),
    (.perform (.touch 4) 26),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 27)),
    (.eval (.call 1 [(.lend (.Via 0 [])), (.lend (.Owner (4, [])))]) (.ignore 28)),
    (.perform (.last 4) 29),
    (.perform (.last 4) 30),
    (.fallTo 33),
    (.openRegion .block 32),
    (.fallTo 33),
    (.perform (.last 4) 34)] ++
    [
    (.perform (.last 4) 35),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 39)),
    (.declare 1 40),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 41)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 42)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 43),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgApartViewBad.evidence = [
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
    row 14 [off, off] [],
    row 15 [off, off] [((.lOpen .block), [])],
    row 16 [off, off] [((.lOpen .block), [])]],
    [
    row 17 [off, off, (.record off (.record off hole)), hole, off] [],
    row 18 [off, off, (.record off (.record off hole)), hole, off] [((.lOpen .block), [])],
    row 19 [off, off, (.record off (.record off hole)), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 20 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 21 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 31 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 22 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 32 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 23 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])] (([(4, (.loan (.loc (2, [.Snd, .Fst]))))], [(4, [])]), []),
    row 33 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 34 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 35 [off, off, (.record onBit (.record onBit (.unit true))), hole, off] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 36 [off, off] [],
    row 37 [off, off] [((.lOpen .block), [])],
    row 38 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 39 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 40 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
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

theorem request_eq : request OgApartViewBad.ifc OgApartViewBad.own OgApartViewBad.ph OgApartViewBad.main_rows
    OgApartViewBad.start OgApartViewBad.result OgApartViewBad.after := rfl

theorem verdict_type : validate11 OgApartViewBad.g OgApartViewBad.ifc OgApartViewBad.own OgApartViewBad.ph
    OgApartViewBad.evidence 0 OgApartViewBad.start OgApartViewBad.main_rows OgApartViewBad.result OgApartViewBad.after = false :=
  OgApartViewBad.verdict

end Core0.OgApartViewBad.Contracts

namespace Core0.OgAssignBuilt.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgAssignBuilt.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned (.record intT intT)) [(.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT)] (.owned (.record intT intT)) [intT, intT]), 6),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [(.record intT (.record unitT intT)), (.record intT (.record unitT intT))]), 20),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT)] (.owned unitT) [intT, (.record intT intT)]), 31),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT), intT, (.record intT intT), (.record intT intT), intT, intT, (.record intT intT), intT]), 40),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 70),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 72),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned (.record intT (.record unitT intT))) []), 73),
    ((OgSpec.descriptor [] (.owned intT) []), 74),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 75),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record unitT intT)))] (.owned intT) []), 76)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 5 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 []))]) (.store (.Owner (2, [.Fst])) 4)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) (.store (.Owner (2, [.Snd])) 5)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 7),
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 9)),
    (.openRegion (.iter 9 9) 10),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.test 11 18)),
    (.openRegion .block 12),
    (.declare 3 13),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 14)),
    (.eval (.call 0 [(.lend (.Via 0 [])), (.lend (.Owner (3, [])))]) (.store (.Via 0 []) 15)),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 16)),
    (.fallTo 17)] ++
    [
    .continueLoop,
    (.fallTo 19),
    (.eval (.call 7 [(.lend (.Via 0 []))]) .give),
    (.openRegion .block 21),
    (.declare 1 22),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (1, [])) 23)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (2 : Int)))]) (.test 24 30)),
    (.openRegion .block 25),
    (.declare 2 26),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (2, [])) 27)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (2, [.Snd, .Snd])) 28)),
    (.eval (.atom (.move (2, []))) (.store (.Owner (1, [])) 29)),
    (.fallTo 30),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) .give),
    (.openRegion .block 32),
    (.declare 2 33),
    (.eval (.call 9 []) (.store (.Owner (2, [])) 34))] ++
    [
    (.eval (.call 10 [(.lend (.Owner (2, [])))]) (.ignore 35)),
    (.declare 3 36),
    (.eval (.atom (.move (2, []))) (.store (.Owner (3, [.Fst])) 37)),
    (.eval (.call 5 [(.lend (.Via 0 [.Snd])), (.lend (.Via 1 []))]) (.store (.Owner (3, [.Snd])) 38)),
    (.eval (.atom (.move (3, []))) (.store (.Via 0 []) 39)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.call 9 []) (.store (.Owner (0, [.Fst])) 43)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd])) 44)),
    (.declare 5 45),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [])) 46)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 47)),
    (.declare 1 48),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (1, [])) 49)),
    (.declare 2 50),
    (.declare 6 51)] ++
    [
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (6, [])) 52)),
    (.eval (.call 11 [(.takeExpr (.call 2 [(.lend (.Owner (6, [])))]))]) (.store (.Owner (2, [])) 53)),
    (.declare 7 54),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (7, [.Fst])) 55)),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.store (.Owner (7, [.Snd])) 56)),
    (.eval (.atom (.move (7, []))) (.store (.Owner (1, [])) 57)),
    (.declare 3 58),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (3, [])) 59)),
    (.declare 4 60),
    (.declare 8 61),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (8, [])) 62)),
    (.eval (.call 1 [(.lend (.Owner (3, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (4, [])) 63)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 64),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 65),
    (.perform (.inspect (.copyInt (.Owner (1, [.Fst])))) 66),
    (.perform (.inspect (.copyInt (.Owner (1, [.Snd])))) 67),
    (.perform (.inspect (.copyInt (.Owner (4, [.Fst])))) 68)] ++
    [
    (.perform (.inspect (.copyInt (.Owner (3, [.Snd])))) 69),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgAssignBuilt.evidence = [
    [
    row 1 [(.record off off), off, (.record off off)] [],
    row 2 [(.record off off), off, (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), off, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, (.record onBit off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [(.record off off), off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 6 [(.record off off), off, off, off] [],
    row 7 [(.record off off), off, off, off] [((.lOpen .block), [])],
    row 8 [(.record off off), off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [(.record off off), off, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [(.record off off), off, onBit, off] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 11 [(.record off off), off, onBit, off] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 18 [(.record off off), off, onBit, off] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 12 [(.record off off), off, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 19 [(.record off off), off, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 13 [(.record off off), off, onBit, off] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 14 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 15 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 16 [(.record off off), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 17 [(.record off off), off, onBit, off] [((.lOpen (.iter 9 9)), []), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 20 [off, (.record off (.record hole off)), (.record off (.record hole off))] [],
    row 21 [off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [])],
    row 22 [off, (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 23 [off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 24 [off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 30 [off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 25 [off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 26 [off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 27 [off, (.record onBit (.record (.unit true) onBit)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])],
    row 28 [off, (.record onBit (.record (.unit true) onBit)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 29 [off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 31 [(.record off off), off, off, (.record off off)] [],
    row 32 [(.record off off), off, off, (.record off off)] [((.lOpen .block), [])],
    row 33 [(.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 34 [(.record off off), off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 35 [(.record off off), off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 2)])],
    row 36 [(.record off off), off, onBit, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 37 [(.record off off), off, off, (.record onBit off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 38 [(.record off off), off, off, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 39 [(.record off off), off, off, (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 40 [(.record off off), (.record off off), off, (.record off off), (.record off off), off, off, (.record off off), off] [],
    row 41 [(.record off off), (.record off off), off, (.record off off), (.record off off), off, off, (.record off off), off] [((.lOpen .block), [])],
    row 42 [(.record off off), (.record off off), off, (.record off off), (.record off off), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [(.record onBit off), (.record off off), off, (.record off off), (.record off off), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 44 [(.record onBit onBit), (.record off off), off, (.record off off), (.record off off), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 45 [(.record onBit onBit), (.record off off), off, (.record off off), (.record off off), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 46 [(.record onBit onBit), (.record off off), off, (.record off off), (.record off off), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 47 [(.record onBit onBit), (.record off off), off, (.record off off), (.record off off), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])],
    row 48 [(.record onBit onBit), (.record off off), off, (.record off off), (.record off off), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 49 [(.record onBit onBit), (.record onBit onBit), off, (.record off off), (.record off off), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]] ++
    [
    row 50 [(.record onBit onBit), (.record onBit onBit), off, (.record off off), (.record off off), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 51 [(.record onBit onBit), (.record onBit onBit), off, (.record off off), (.record off off), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 52 [(.record onBit onBit), (.record onBit onBit), off, (.record off off), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 53 [(.record onBit onBit), (.record onBit onBit), onBit, (.record off off), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 54 [(.record onBit onBit), (.record onBit onBit), onBit, (.record off off), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 55 [(.record onBit onBit), (.record onBit onBit), onBit, (.record off off), (.record off off), onBit, onBit, (.record onBit off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 56 [(.record onBit onBit), (.record onBit onBit), onBit, (.record off off), (.record off off), onBit, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 57 [(.record onBit onBit), (.record onBit onBit), onBit, (.record off off), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 58 [(.record onBit onBit), (.record onBit onBit), onBit, (.record off off), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 59 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]] ++
    [
    row 60 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 61 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record off off), onBit, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 62 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record off off), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 63 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 64 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 65 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 66 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 67 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 68 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])],
    row 69 [(.record onBit onBit), (.record onBit onBit), onBit, (.record onBit onBit), (.record onBit onBit), onBit, onBit, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4), (.retireLocal 3), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 1), (.retireLocal 5), (.retireLocal 0)])]],
    [
    row 70 [off, off] []],
    [
    row 71 [off, onBit] []],
    [
    row 72 [(.record off off)] []],
    [
    row 73 [(.record off (.record hole off))] []],
    [
    row 74 [] []],
    [
    row 75 [off] []],
    [
    row 76 [(.record onBit (.record (.unit true) onBit))] []]] := by rfl

theorem request_eq : request OgAssignBuilt.ifc OgAssignBuilt.own OgAssignBuilt.ph OgAssignBuilt.main_rows
    OgAssignBuilt.start OgAssignBuilt.result OgAssignBuilt.after := rfl

theorem verdict_type : validate11 OgAssignBuilt.g OgAssignBuilt.ifc OgAssignBuilt.own OgAssignBuilt.ph
    OgAssignBuilt.evidence 0 OgAssignBuilt.start OgAssignBuilt.main_rows OgAssignBuilt.result OgAssignBuilt.after = true :=
  OgAssignBuilt.verdict

end Core0.OgAssignBuilt.Contracts

namespace Core0.OgAssignBuiltBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgAssignBuiltBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record (.record intT (.record intT unitT)) intT), unitT, (.record (.record intT (.record intT unitT)) intT)]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 29),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT unitT)))] (.owned intT) []), 30)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 5)),
    (.declare 1 6),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (1, [])) 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (2, [.Fst])) 9)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (2, [.Fst, .Snd, .Fst])) 10)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [.Snd])) 11)),
    (.eval (.call 3 [(.lend (.Owner (2, [.Fst])))]) (.test 12 22)),
    (.openRegion .block 13),
    (.perform (.watch 4 (2, [.Fst, .Snd, .Fst]) []) 14),
    (.declare 4 15),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.unit ()))))) (.store (.Owner (4, [.Fst])) 16)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [.Snd])) 17))] ++
    [
    (.eval (.atom (.move (4, []))) (.store (.Owner (2, [])) 18)),
    (.perform (.touch 4) 19),
    (.perform (.last 4) 20),
    (.perform (.last 4) 21),
    (.fallTo 24),
    (.openRegion .block 23),
    (.fallTo 24),
    (.perform (.last 4) 25),
    (.perform (.inspect (.copyInt (.Owner (2, [.Snd])))) 26),
    (.perform (.last 4) 27),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgAssignBuiltBad.evidence = [
    [
    row 1 [off, off, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [],
    row 2 [off, off, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [])],
    row 3 [off, off, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [onBit, off, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [onBit, off, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, off, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 7 [onBit, onBit, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [onBit, onBit, (.record (.record off (.record off hole)) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 9 [onBit, onBit, (.record (.record onBit (.record onBit (.unit true))) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 10 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) off), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 12 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 22 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 13 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 23 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 14 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), []),
    row 24 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 15 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), []),
    row 25 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 16 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record onBit (.record onBit (.unit true))) off)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), [])] ++
    [
    row 26 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 17 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record onBit (.record onBit (.unit true))) onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])] (([(4, (.loan (.loc (2, [.Fst, .Snd, .Fst]))))], [(4, [])]), []),
    row 27 [off, onBit, (.record (.record onBit (.record onBit (.unit true))) onBit), hole, (.record (.record off (.record off hole)) off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 28 [] []],
    [
    row 29 [off] []],
    [
    row 30 [(.record off (.record off hole))] []]] := by rfl

theorem request_eq : request OgAssignBuiltBad.ifc OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.main_rows
    OgAssignBuiltBad.start OgAssignBuiltBad.result OgAssignBuiltBad.after := rfl

theorem verdict_type : validate11 OgAssignBuiltBad.g OgAssignBuiltBad.ifc OgAssignBuiltBad.own OgAssignBuiltBad.ph
    OgAssignBuiltBad.evidence 0 OgAssignBuiltBad.start OgAssignBuiltBad.main_rows OgAssignBuiltBad.result OgAssignBuiltBad.after = false :=
  OgAssignBuiltBad.verdict

end Core0.OgAssignBuiltBad.Contracts
