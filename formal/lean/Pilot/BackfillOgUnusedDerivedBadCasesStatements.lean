import Pilot.BackfillOgUnusedDerivedBadCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgUnusedDerivedBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgUnusedDerivedBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT (.record (.record intT (.record unitT (.record intT intT))) intT))), unitT, unitT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 63),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record (.record intT (.record unitT (.record intT intT))) intT))))] (.owned intT) []), 64),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) []), 65)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))) (.int (0 : Int))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [.Snd, .Snd, .Fst, .Snd, .Snd, .Fst])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Fst, .Snd, .Snd, .Snd])) 7)),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 8)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 9 48)),
    (.openRegion .block 10),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Fst, .Fst]) 11),
    (.perform (.watch 4 (0, [.Snd, .Snd]) [.Fst, .Snd, .Fst]) 12),
    (.perform (.watch 5 (0, [.Snd, .Snd]) [.Fst, .Snd, .Snd, .Fst]) 13),
    (.perform (.watch 6 (0, [.Snd, .Snd]) [.Fst, .Snd, .Snd, .Snd]) 14),
    (.perform (.watch 7 (0, [.Snd, .Snd]) [.Snd]) 15),
    (.eval (.call 3 [(.lend (.Owner (0, [.Snd, .Snd, .Fst])))]) (.test 16 42)),
    (.openRegion .block 17)] ++
    [
    (.perform (.watch 8 (0, [.Snd, .Snd, .Fst, .Snd, .Snd]) [.Fst]) 18),
    (.perform (.watch 9 (0, [.Snd, .Snd, .Fst, .Snd, .Snd]) [.Snd]) 19),
    (.perform (.last 3) 20),
    (.perform (.last 4) 21),
    (.perform (.last 5) 22),
    (.perform (.last 6) 23),
    (.perform (.last 7) 24),
    (.openRegion .block 25),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))) (.int (0 : Int))))))) (.store (.Owner (0, [])) 26)),
    (.perform (.touch 8) 27),
    (.perform (.last 8) 28),
    (.perform (.last 9) 29),
    (.fallTo 30),
    (.perform (.last 8) 31),
    (.perform (.last 9) 32),
    (.fallTo 33),
    (.perform (.last 3) 34)] ++
    [
    (.perform (.last 4) 35),
    (.perform (.last 5) 36),
    (.perform (.last 6) 37),
    (.perform (.last 7) 38),
    (.fallTo 48),
    (.perform (.last 8) 40),
    (.perform (.last 9) 41),
    (.fallTo 42),
    (.perform (.last 3) 43),
    (.perform (.last 4) 44),
    (.perform (.last 5) 45),
    (.perform (.last 6) 46),
    (.perform (.last 7) 47),
    (.fallTo 48),
    (.perform (.last 3) 49),
    (.perform (.last 4) 50),
    (.perform (.last 5) 51)] ++
    [
    (.perform (.last 6) 52),
    (.perform (.last 7) 53),
    (.perform (.last 8) 54),
    (.perform (.last 9) 55),
    (.perform (.last 3) 56),
    (.perform (.last 4) 57),
    (.perform (.last 5) 58),
    (.perform (.last 6) 59),
    (.perform (.last 7) 60),
    (.perform (.last 8) 61),
    (.perform (.last 9) 62),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgUnusedDerivedBad.evidence = [
    [
    row 1 [(.record off (.record hole (.record (.record off (.record hole (.record off off))) off))), hole, hole] [],
    row 2 [(.record off (.record hole (.record (.record off (.record hole (.record off off))) off))), hole, hole] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record (.record off (.record hole (.record off off))) off))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 9 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 48 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 10 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 49 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Fst, .Fst])]), []),
    row 50 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd]))))], [(4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 51 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd]))))], [(5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 52 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd]))))], [(6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 53 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 15 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 54 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 42 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 55 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 43 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst])]), []),
    row 56 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 18 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 44 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst])]), [])] ++
    [
    row 57 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(3, (.loan (.loc (0, [.Snd, .Snd])))), (4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst]), (3, [.Fst, .Fst])]), []),
    row 45 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd])]), []),
    row 58 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(4, (.loan (.loc (0, [.Snd, .Snd])))), (5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst]), (4, [.Fst, .Snd, .Fst])]), []),
    row 46 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd]))))], [(7, [.Snd])]), []),
    row 59 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(5, (.loan (.loc (0, [.Snd, .Snd])))), (6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd]), (5, [.Fst, .Snd, .Snd, .Fst])]), []),
    row 47 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 60 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 22 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(6, (.loan (.loc (0, [.Snd, .Snd])))), (7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd]), (6, [.Fst, .Snd, .Snd, .Snd])]), []),
    row 61 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(7, (.loan (.loc (0, [.Snd, .Snd])))), (8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst]), (7, [.Snd])]), []),
    row 62 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst])]), []),
    row 25 [(.record onBit (.record (.unit true) (.record (.record onBit (.record (.unit true) (.record onBit onBit))) onBit))), hole, hole] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])] (([(8, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd])))), (9, (.loan (.loc (0, [.Snd, .Snd, .Fst, .Snd, .Snd]))))], [(9, [.Snd]), (8, [.Fst])]), [])],
    [
    row 63 [] []],
    [
    row 64 [(.record off (.record hole (.record (.record off (.record hole (.record off off))) off)))] []],
    [
    row 65 [(.record off (.record hole (.record off off)))] []]] := by rfl

theorem request_eq : request OgUnusedDerivedBad.ifc OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.main_rows
    OgUnusedDerivedBad.start OgUnusedDerivedBad.result OgUnusedDerivedBad.after := rfl

theorem verdict_type : validate11 OgUnusedDerivedBad.g OgUnusedDerivedBad.ifc OgUnusedDerivedBad.own OgUnusedDerivedBad.ph
    OgUnusedDerivedBad.evidence 0 OgUnusedDerivedBad.start OgUnusedDerivedBad.main_rows OgUnusedDerivedBad.result OgUnusedDerivedBad.after = false :=
  OgUnusedDerivedBad.verdict

end Core0.OgUnusedDerivedBad.Contracts

namespace Core0.OgViewBranch.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewBranch.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record unitT unitT))))] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record unitT (.record unitT unitT)))))] (.view .Shared intT (.default false)) []), 10),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT (.record unitT (.record unitT unitT)))), (.record intT (.record unitT (.record unitT unitT)))]), 19),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record unitT unitT))))] (.owned intT) []), 39),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 40),
    ((OgSpec.descriptor [] (.owned intT) []), 41),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 42)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 3 5)),
    (.openRegion .block 4),
    (.returnView 0 [.Fst]),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 6 8)),
    (.openRegion .block 7),
    (.returnView 0 [.Fst]),
    (.openRegion .block 9),
    (.returnView 0 [.Fst]),
    (.openRegion .block 11),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst]))]) (.test 12 14)),
    (.openRegion .block 13),
    (.returnView 0 [.Fst]),
    (.eval (.call 3 [(.lend (.Via 0 [.Snd]))]) (.test 15 17)),
    (.openRegion .block 16),
    (.returnView 0 [.Fst])] ++
    [
    (.openRegion .block 18),
    (.returnView 0 [.Fst]),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 22)),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.unit ()) (.unit ())))))) (.store (.Owner (0, [.Snd])) 23)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.bindView 24)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 25),
    (.endChild 26),
    (.fallTo 27),
    (.declare 1 28),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.unit ()) (.record (.unit ()) (.unit ())))))) (.store (.Owner (1, [])) 29)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.bindView 30)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 31),
    (.endChild 32),
    (.fallTo 33),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst])))]) (.ignore 34))] ++
    [
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.bindView 35)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 36),
    (.endChild 37),
    (.fallTo 38),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewBranch.evidence = [
    [
    row 1 [(.record off (.record hole (.record hole hole)))] [],
    row 2 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), [])],
    row 5 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), [])],
    row 4 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 6 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), [])],
    row 8 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), [])],
    row 7 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 9 [(.record off (.record hole (.record hole hole)))] [((.lOpen .block), []), ((.lOpen .block), [])]],
    [
    row 10 [(.record off (.record off (.record hole (.record hole hole))))] [],
    row 11 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), [])],
    row 12 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), [])],
    row 14 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), [])],
    row 13 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 15 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), [])],
    row 17 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), [])],
    row 16 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 18 [(.record off (.record off (.record hole (.record hole hole))))] [((.lOpen .block), []), ((.lOpen .block), [])]],
    [
    row 19 [(.record off (.record off (.record hole (.record hole hole)))), (.record off (.record hole (.record hole hole)))] [],
    row 20 [(.record off (.record off (.record hole (.record hole hole)))), (.record off (.record hole (.record hole hole)))] [((.lOpen .block), [])],
    row 21 [(.record off (.record off (.record hole (.record hole hole)))), (.record off (.record hole (.record hole hole)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [(.record onBit (.record off (.record hole (.record hole hole)))), (.record off (.record hole (.record hole hole)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 24 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 25 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 25 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 26 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 27 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record off (.record hole (.record hole hole)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 29 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 30 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 35 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 35 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 36 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 36 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 37 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 38 [(.record onBit (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))), (.record onBit (.record (.unit true) (.record (.unit true) (.unit true))))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 39 [(.record off (.record hole (.record hole hole)))] []],
    [
    row 40 [off] []],
    [
    row 41 [] []],
    [
    row 42 [off] []]] := by rfl

theorem request_eq : request OgViewBranch.ifc OgViewBranch.own OgViewBranch.ph OgViewBranch.main_rows
    OgViewBranch.start OgViewBranch.result OgViewBranch.after := rfl

theorem verdict_type : validate11 OgViewBranch.g OgViewBranch.ifc OgViewBranch.own OgViewBranch.ph
    OgViewBranch.evidence 0 OgViewBranch.start OgViewBranch.main_rows OgViewBranch.result OgViewBranch.after = true :=
  OgViewBranch.verdict

end Core0.OgViewBranch.Contracts

namespace Core0.OgViewBranchBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewBranchBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT (.record unitT unitT))))] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT (.record unitT unitT)))]), 8),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT unitT)))] (.owned intT) []), 17),
    ((OgSpec.descriptor [] (.owned intT) []), 18)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.defer [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0 : Int))))] 3),
    (.eval (.call 2 [(.lend (.Via 0 [.Snd]))]) (.test 4 6)),
    (.openRegion .block 5),
    (.returnView 0 [.Fst]),
    (.openRegion .block 7),
    (.returnView 0 [.Fst]),
    (.openRegion .block 9),
    (.declare 0 10),
    (.eval (.call 3 []) (.store (.Owner (0, [.Fst])) 11)),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.unit ()))))) (.store (.Owner (0, [.Snd])) 12)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.bindView 13)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 14),
    (.endChild 15),
    (.fallTo 16),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewBranchBad.evidence = [
    [
    row 1 [(.record off (.record off (.record hole hole)))] [],
    row 2 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), [])],
    row 3 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0 : Int))))])],
    row 4 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0 : Int))))])],
    row 6 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0 : Int))))])],
    row 5 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), []), ((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0 : Int))))])],
    row 7 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), []), ((.lOpen .block), [(.inspect (.copyInt (.Via 0 [.Fst]))), (.assign (.Via 0 [.Fst]) (.lit (.int (0 : Int))))])]],
    [
    row 8 [(.record off (.record off (.record hole hole)))] [],
    row 9 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), [])],
    row 10 [(.record off (.record off (.record hole hole)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [(.record onBit (.record off (.record hole hole)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 12 [(.record onBit (.record onBit (.record (.unit true) (.unit true))))] [((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit (.record onBit (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 13 [(.record onBit (.record onBit (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit (.record onBit (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 14 [(.record onBit (.record onBit (.record (.unit true) (.unit true))))] [((.lChild .Shared (.loc (0, [.Snd, .Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit (.record onBit (.record (.unit true) (.unit true))))] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])]] ++
    [
    row 16 [(.record onBit (.record onBit (.record (.unit true) (.unit true))))] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 17 [(.record off (.record hole hole))] []],
    [
    row 18 [] []]] := by rfl

theorem request_eq : request OgViewBranchBad.ifc OgViewBranchBad.own OgViewBranchBad.ph OgViewBranchBad.main_rows
    OgViewBranchBad.start OgViewBranchBad.result OgViewBranchBad.after := rfl

theorem verdict_type : validate11 OgViewBranchBad.g OgViewBranchBad.ifc OgViewBranchBad.own OgViewBranchBad.ph
    OgViewBranchBad.evidence 0 OgViewBranchBad.start OgViewBranchBad.main_rows OgViewBranchBad.result OgViewBranchBad.after = false :=
  OgViewBranchBad.verdict

end Core0.OgViewBranchBad.Contracts

namespace Core0.OgViewField.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewField.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, (.record intT intT))] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT)]), 3)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.returnView 1 [.Snd]),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.record (.int (3 : Int)) (.int (4 : Int))))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (0, [.Fst])) 13)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Fst])))) 14),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewField.evidence = [
    [
    row 1 [(.record off off), (.record off off)] [],
    row 2 [(.record off off), (.record off off)] [((.lOpen .block), [])]],
    [
    row 3 [(.record off off), (.record off off)] [],
    row 4 [(.record off off), (.record off off)] [((.lOpen .block), [])],
    row 5 [(.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [.Snd])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 10 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Fst])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (0, [.Snd])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [.Fst])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record onBit onBit), (.record onBit onBit)] [((.lChild .Shared (.loc (1, [.Snd])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 11 [(.record onBit onBit), (.record onBit onBit)] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [(.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]]] := by rfl

theorem request_eq : request OgViewField.ifc OgViewField.own OgViewField.ph OgViewField.main_rows
    OgViewField.start OgViewField.result OgViewField.after := rfl

theorem verdict_type : validate11 OgViewField.g OgViewField.ifc OgViewField.own OgViewField.ph
    OgViewField.evidence 0 OgViewField.start OgViewField.main_rows OgViewField.result OgViewField.after = true :=
  OgViewField.verdict

end Core0.OgViewField.Contracts

namespace Core0.OgViewListAlias.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewListAlias.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 17),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 18)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (0, []) []) 7),
    (.perform (.alias 3 2) 8),
    (.perform (.watch 2 (3, []) []) 9),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 10)),
    (.perform (.touch 3) 11),
    (.perform (.last 3) 12),
    (.perform (.touch 2) 13),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.perform (.last 2) 16),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewListAlias.evidence = [
    [
    row 1 [off, hole, hole, off] [],
    row 2 [off, hole, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 6 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 7 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 8 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []),
    row 9 [onBit, hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, [])))), (3, (.loan (.loc (0, []))))], [(2, []), (3, [])]), [])],
    [
    row 17 [] []],
    [
    row 18 [off] []]] := by rfl

theorem request_eq : request OgViewListAlias.ifc OgViewListAlias.own OgViewListAlias.ph OgViewListAlias.main_rows
    OgViewListAlias.start OgViewListAlias.result OgViewListAlias.after := rfl

theorem verdict_type : validate11 OgViewListAlias.g OgViewListAlias.ifc OgViewListAlias.own OgViewListAlias.ph
    OgViewListAlias.evidence 0 OgViewListAlias.start OgViewListAlias.main_rows OgViewListAlias.result OgViewListAlias.after = false :=
  OgViewListAlias.verdict

end Core0.OgViewListAlias.Contracts

namespace Core0.OgViewListSort.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewListSort.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 19),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 20)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (2, []) []) 7),
    (.perform (.touch 2) 8),
    (.perform (.watch 3 (0, []) []) 9),
    (.perform (.touch 2) 10),
    (.perform (.touch 3) 11),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.perform (.touch 2) 13),
    (.perform (.touch 3) 14),
    (.perform (.last 2) 15),
    (.perform (.last 3) 16),
    (.perform (.last 2) 17)] ++
    [
    (.perform (.last 3) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewListSort.evidence = [
    [
    row 1 [off, hole, off] [],
    row 2 [off, hole, off] [((.lOpen .block), [])],
    row 3 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, []))))], [(2, [])]), []),
    row 8 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, []))))], [(2, [])]), []),
    row 9 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []),
    row 10 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])],
    [
    row 19 [] []],
    [
    row 20 [off] []]] := by rfl

theorem request_eq : request OgViewListSort.ifc OgViewListSort.own OgViewListSort.ph OgViewListSort.main_rows
    OgViewListSort.start OgViewListSort.result OgViewListSort.after := rfl

theorem verdict_type : validate11 OgViewListSort.g OgViewListSort.ifc OgViewListSort.own OgViewListSort.ph
    OgViewListSort.evidence 0 OgViewListSort.start OgViewListSort.main_rows OgViewListSort.result OgViewListSort.after = false :=
  OgViewListSort.verdict

end Core0.OgViewListSort.Contracts

namespace Core0.OgViewRead.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewRead.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, (.record intT intT))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, unitT, (.record intT intT)]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byMut, (.record intT (.record intT intT))), (.byTake, intT)] (.owned intT) [intT, intT]), 18),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), (.record intT intT), (.record intT intT), intT, (.record intT (.record intT intT)), intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT intT), (.record intT intT), intT]), 28),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, (.record intT intT))] (.owned intT) []), 67),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 68),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 69),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT))), (.byTake, intT), (.byTake, intT)] (.owned intT) []), 70),
    ((OgSpec.descriptor [] (.owned (.record intT intT)) []), 71),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byTake, (.record intT (.record intT intT)))] (.owned (.record intT intT)) []), 72),
    ((OgSpec.descriptor [] (.owned intT) []), 73),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 74),
    ((OgSpec.descriptor [] (.owned (.record intT (.record intT intT))) []), 75)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 4 7),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 8)),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 5 [(.lend (.Via 1 []))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.call 6 [(.lend (.Owner (2, []))), (.takeExpr (.call 4 [(.lend (.Via 0 [])), (.lend (.Owner (4, [])))]))]) (.store (.Owner (2, [])) 14)),
    (.fallTo 15),
    .continueLoop,
    (.fallTo 17)] ++
    [
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 19),
    (.declare 3 20),
    (.declare 4 21),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (4, [])) 22)),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.test 23 26)),
    (.openRegion .block 24),
    (.eval (.call 7 [(.lend (.Via 1 [])), (.takeLiteral (.int (0 : Int))), (.takeMove (2, []))]) (.store (.Owner (4, [])) 25)),
    (.fallTo 26),
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (3, [])) 27)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 29),
    (.declare 0 30),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 31)),
    (.declare 1 32),
    (.declare 6 33),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (6, [])) 34))] ++
    [
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (6, [.Fst])) 35)),
    (.eval (.atom (.lit (.int (7 : Int)))) (.store (.Owner (6, [.Snd, .Fst])) 36)),
    (.eval (.call 10 []) (.store (.Owner (6, [.Snd, .Snd])) 37)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.store (.Owner (1, [])) 38)),
    (.declare 2 39),
    (.declare 7 40),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (7, [])) 41)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (7, [.Fst])) 42)),
    (.eval (.atom (.lit (.int (9 : Int)))) (.store (.Owner (7, [.Snd, .Fst])) 43)),
    (.eval (.call 10 []) (.store (.Owner (7, [.Snd, .Snd])) 44)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (7, []))]) (.store (.Owner (2, [])) 45)),
    (.declare 3 46),
    (.eval (.call 10 []) (.store (.Owner (3, [])) 47)),
    (.declare 8 48),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (8, [])) 49)),
    (.eval (.atom (.copyInt (.Owner (1, [.Fst])))) (.store (.Owner (8, [.Fst])) 50)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (8, [.Snd])) 51))] ++
    [
    (.eval (.call 11 [(.lend (.Owner (3, []))), (.takeMove (8, []))]) (.ignore 52)),
    (.declare 9 53),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (9, [])) 54)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (9, [.Fst])) 55)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (9, [.Snd])) 56)),
    (.eval (.call 11 [(.lend (.Owner (3, []))), (.takeMove (9, []))]) (.ignore 57)),
    (.declare 4 58),
    (.eval (.call 12 []) (.store (.Owner (4, [])) 59)),
    (.declare 5 60),
    (.declare 10 61),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (10, [])) 62)),
    (.eval (.call 2 [(.lend (.Owner (10, []))), (.lend (.Owner (4, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [])) 63)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 64)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 65)),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 66),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewRead.evidence = [
    [
    row 1 [(.record off off), (.record off off), off] [],
    row 2 [(.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [(.record off off), off, off, hole, (.record off off)] [],
    row 6 [(.record off off), off, off, hole, (.record off off)] [((.lOpen .block), [])],
    row 7 [(.record off off), off, off, hole, (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 8 [(.record off off), off, off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)])],
    row 9 [(.record off off), off, off, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 10 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 11 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 12 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 16 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 13 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]] ++
    [
    row 17 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 14 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 15 [(.record off off), off, onBit, hole, (.record onBit onBit)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]],
    [
    row 18 [off, (.record off (.record off off)), onBit, off, off] [],
    row 19 [off, (.record off (.record off off)), onBit, off, off] [((.lOpen .block), [])],
    row 20 [off, (.record off (.record off off)), onBit, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 21 [off, (.record off (.record off off)), onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 22 [off, (.record off (.record off off)), onBit, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 23 [off, (.record off (.record off off)), onBit, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 26 [off, (.record off (.record off off)), onBit, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 24 [off, (.record off (.record off off)), onBit, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 27 [off, (.record off (.record off off)), onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 25 [off, (.record off (.record off off)), off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]] ++
    [
    row 26 [off, (.record off (.record off off)), off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 27 [off, (.record off (.record off off)), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 28 [(.record off off), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [],
    row 29 [(.record off off), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [])],
    row 30 [(.record off off), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 31 [(.record onBit onBit), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [(.record onBit onBit), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record onBit onBit), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 34 [(.record onBit onBit), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 35 [(.record onBit onBit), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [(.record onBit onBit), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 37 [(.record onBit onBit), (.record off off), (.record off off), off, (.record off (.record off off)), off, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 38 [(.record onBit onBit), (.record onBit onBit), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [(.record onBit onBit), (.record onBit onBit), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [(.record onBit onBit), (.record onBit onBit), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [(.record onBit onBit), (.record onBit onBit), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [(.record onBit onBit), (.record onBit onBit), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [(.record onBit onBit), (.record onBit onBit), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [(.record onBit onBit), (.record onBit onBit), (.record off off), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record onBit (.record onBit onBit)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), off, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 48 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record onBit onBit), (.record off off), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 58 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record off (.record off off)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), onBit, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), onBit, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), onBit, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [(.record onBit onBit), (.record onBit onBit), (.record onBit onBit), onBit, (.record onBit (.record onBit onBit)), onBit, (.record off (.record off off)), (.record off (.record off off)), (.record off off), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 9), (.retireLocal 8), (.retireLocal 3), (.retireLocal 7), (.retireLocal 2), (.retireLocal 6), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 67 [(.record off off), (.record off off)] []],
    [
    row 68 [off] []],
    [
    row 69 [off, onBit] []],
    [
    row 70 [(.record off (.record off off)), onBit, onBit] []],
    [
    row 71 [] []],
    [
    row 72 [(.record off off), (.record onBit (.record onBit onBit))] []],
    [
    row 73 [] []],
    [
    row 74 [off, (.record onBit onBit)] []],
    [
    row 75 [] []]] := by rfl

theorem request_eq : request OgViewRead.ifc OgViewRead.own OgViewRead.ph OgViewRead.main_rows
    OgViewRead.start OgViewRead.result OgViewRead.after := rfl

theorem verdict_type : validate11 OgViewRead.g OgViewRead.ifc OgViewRead.own OgViewRead.ph
    OgViewRead.evidence 0 OgViewRead.start OgViewRead.main_rows OgViewRead.result OgViewRead.after = true :=
  OgViewRead.verdict

end Core0.OgViewRead.Contracts

namespace Core0.OgViewReadBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewReadBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned unitT) []), 1),
    ((OgSpec.descriptor [] (.owned intT) [(.record intT intT), (.record intT intT), (.record intT (.record intT intT)), intT]), 4),
    ((OgSpec.descriptor [] (.owned unitT) []), 18),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 21),
    ((OgSpec.descriptor [] (.owned (.record intT intT)) []), 22),
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byTake, (.record intT (.record intT intT)))] (.owned (.record intT intT)) []), 23),
    ((OgSpec.descriptor [] (.owned intT) []), 24),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, (.record intT intT))] (.owned intT) []), 25)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 7)),
    (.declare 1 8),
    (.declare 2 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (2, [])) 10)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [.Fst])) 11)),
    (.eval (.atom (.lit (.int (7 : Int)))) (.store (.Owner (2, [.Snd, .Fst])) 12)),
    (.eval (.call 6 []) (.store (.Owner (2, [.Snd, .Snd])) 13)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeMove (2, []))]) (.store (.Owner (1, [])) 14)),
    (.eval (.call 0 [(.takeMove (0, []))]) (.ignore 15)),
    (.declare 3 16),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 17))] ++
    [
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 19),
    (.eval (.call 1 []) (.ignore 20)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewReadBad.evidence = [
    [
    row 1 [(.record onBit onBit)] [],
    row 2 [(.record onBit onBit)] [((.lOpen .block), [])],
    row 3 [(.record onBit onBit)] [((.lOpen .block), [])]],
    [
    row 4 [(.record off off), (.record off off), (.record off (.record off off)), off] [],
    row 5 [(.record off off), (.record off off), (.record off (.record off off)), off] [((.lOpen .block), [])],
    row 6 [(.record off off), (.record off off), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [(.record onBit onBit), (.record off off), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 8 [(.record onBit onBit), (.record off off), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [(.record onBit onBit), (.record off off), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 10 [(.record onBit onBit), (.record off off), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 11 [(.record onBit onBit), (.record off off), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 12 [(.record onBit onBit), (.record off off), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 13 [(.record onBit onBit), (.record off off), (.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 14 [(.record onBit onBit), (.record onBit onBit), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 15 [(.record off off), (.record onBit onBit), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 16 [(.record off off), (.record onBit onBit), (.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 18 [] [],
    row 19 [] [((.lOpen .block), [])],
    row 20 [] [((.lOpen .block), [])]],
    [
    row 21 [(.record off off)] []],
    [
    row 22 [] []],
    [
    row 23 [(.record off off), (.record onBit (.record onBit onBit))] []],
    [
    row 24 [] []],
    [
    row 25 [(.record off off), (.record off off)] []]] := by rfl

theorem request_eq : request OgViewReadBad.ifc OgViewReadBad.own OgViewReadBad.ph OgViewReadBad.main_rows
    OgViewReadBad.start OgViewReadBad.result OgViewReadBad.after := rfl

theorem verdict_type : validate11 OgViewReadBad.g OgViewReadBad.ifc OgViewReadBad.own OgViewReadBad.ph
    OgViewReadBad.evidence 0 OgViewReadBad.start OgViewReadBad.main_rows OgViewReadBad.result OgViewReadBad.after = false :=
  OgViewReadBad.verdict

end Core0.OgViewReadBad.Contracts

namespace Core0.OgViewReturnBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgViewReturnBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 5),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT))), (.byTake, intT)] (.owned intT) [unitT, intT, intT]), 9),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT intT)), intT]), 25),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, (.record intT (.record intT intT))), (.byTake, intT), (.byTake, intT)] (.owned intT) []), 35),
    ((OgSpec.descriptor [] (.owned (.record intT (.record intT intT))) []), 36),
    ((OgSpec.descriptor [] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 38)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.takeExpr (.call 4 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 10),
    (.declare 3 11),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 12)),
    (.perform (.watch 3 (1, []) []) 13),
    (.openRegion (.iter 13 13) 14),
    (.perform (.touch 3) 15),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.test 16 22)),
    (.openRegion .block 17)] ++
    [
    (.declare 4 18),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeExpr (.call 0 [(.takeMove (1, []))])), (.takeExpr (.call 1 [(.lend (.Owner (3, [])))]))]) (.store (.Owner (4, [])) 19)),
    (.perform (.last 3) 20),
    (.eval (.atom (.move (4, []))) .give),
    .continueLoop,
    (.perform (.last 3) 23),
    (.fallTo 24),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 28)),
    (.declare 1 29),
    (.eval (.call 8 []) (.store (.Owner (1, [])) 30)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.takeLiteral (.int (4 : Int)))]) (.ignore 31)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 32)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgViewReturnBad.evidence = [
    [
    row 1 [onBit, off] [],
    row 2 [onBit, off] [((.lOpen .block), [])],
    row 3 [onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, off] [],
    row 6 [off, off] [((.lOpen .block), [])],
    row 7 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 9 [(.record off (.record off off)), onBit, hole, off, off] [],
    row 10 [(.record off (.record off off)), onBit, hole, off, off] [((.lOpen .block), [])],
    row 11 [(.record off (.record off off)), onBit, hole, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 13 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), []),
    row 14 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), []),
    row 15 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), []),
    row 16 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), []),
    row 22 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), []),
    row 17 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), [])] ++
    [
    row 23 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])],
    row 18 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 13 13)), []), ((.lOpen .block), [(.retireLocal 3)])] (([(3, (.loan (.loc (1, []))))], [(3, [])]), []),
    row 24 [(.record off (.record off off)), onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 25 [(.record off (.record off off)), off] [],
    row 26 [(.record off (.record off off)), off] [((.lOpen .block), [])],
    row 27 [(.record off (.record off off)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [(.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [(.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 30 [(.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [(.record onBit (.record onBit onBit)), onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [(.record onBit (.record onBit onBit)), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 33 [off] []],
    [
    row 34 [onBit] []],
    [
    row 35 [(.record off (.record off off)), onBit, onBit] []],
    [
    row 36 [] []],
    [
    row 37 [] []],
    [
    row 38 [off, onBit] []]] := by rfl

theorem request_eq : request OgViewReturnBad.ifc OgViewReturnBad.own OgViewReturnBad.ph OgViewReturnBad.main_rows
    OgViewReturnBad.start OgViewReturnBad.result OgViewReturnBad.after := rfl

theorem verdict_type : validate11 OgViewReturnBad.g OgViewReturnBad.ifc OgViewReturnBad.own OgViewReturnBad.ph
    OgViewReturnBad.evidence 0 OgViewReturnBad.start OgViewReturnBad.main_rows OgViewReturnBad.result OgViewReturnBad.after = false :=
  OgViewReturnBad.verdict

end Core0.OgViewReturnBad.Contracts
