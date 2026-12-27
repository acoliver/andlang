import Pilot.BackfillOgStaticTextCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgStaticText.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgStaticText.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT (.record intT (.record intT intT))))) [(.record intT (.record unitT (.record intT (.record intT intT)))), (.record intT (.record unitT (.record intT (.record intT intT)))), (.record intT (.record unitT (.record intT (.record intT intT))))]), 5),
    ((OgSpec.descriptor [(.byTake, (.record intT (.record intT intT)))] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record (.record intT intT) unitT))) [(.record intT (.record (.record intT intT) unitT))]), 24),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT, (.record intT (.record (.record intT intT) unitT)), intT, intT, intT, intT, (.record intT (.record unitT (.record intT (.record intT intT)))), intT, intT, (.record intT (.record intT intT))]), 36),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 91),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT (.record intT intT)))))] (.owned intT) []), 92),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 93),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 94),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) unitT)))] (.owned intT) []), 95)]
    ([
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 7 14)),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 11)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (1, [.Snd, .Snd, .Snd, .Fst])) 12)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd, .Snd, .Snd, .Snd])) 13)),
    (.eval (.atom (.move (1, []))) .give),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.test 15 19)),
    (.openRegion .block 16),
    (.declare 2 17)] ++
    [
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (2, [])) 18)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 20),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))) (.store (.Owner (3, [])) 21)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 23),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Fst])))) .give),
    (.openRegion .block 25),
    (.declare 1 26),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (2 : Int)))]) (.test 27 32)),
    (.openRegion .block 28),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [.Snd, .Fst, .Fst])) 30)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (1, [.Snd, .Fst, .Snd])) 31)),
    (.fallTo 35),
    (.openRegion .block 33),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.unit ()))))) (.store (.Owner (1, [])) 34))] ++
    [
    (.fallTo 35),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 37),
    (.declare 0 38),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 39)),
    (.declare 1 40),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 41)),
    (.declare 7 42),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (7, [])) 43)),
    (.openRegion (.iter 43 43) 44),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.lend (.Owner (7, [])))]) (.test 45 61)),
    (.openRegion .block 46),
    (.declare 8 47),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (8, [])) 48)),
    (.eval (.call 6 [(.lend (.Owner (8, [])))]) (.test 49 58)),
    (.openRegion .block 50),
    (.perform (.watch 7 (8, [.Snd, .Snd]) [.Fst]) 51)] ++
    [
    (.perform (.watch 8 (8, [.Snd, .Snd]) [.Snd, .Fst]) 52),
    (.perform (.watch 9 (8, [.Snd, .Snd]) [.Snd, .Snd]) 53),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeExpr (.call 5 [(.lend (.Owner (8, [.Snd, .Snd, .Snd, .Fst]))), (.takeExpr (.call 7 [(.lend (.Owner (8, [.Snd, .Snd, .Fst])))]))]))]) (.store (.Owner (0, [])) 54)),
    (.perform (.last 7) 55),
    (.perform (.last 8) 56),
    (.perform (.last 9) 57),
    (.fallTo 58),
    (.fallTo 59),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 60)),
    .continueLoop,
    (.fallTo 62),
    (.perform (.last 7) 63),
    (.perform (.last 8) 64),
    (.perform (.last 9) 65),
    (.declare 3 66),
    (.declare 9 67),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (9, [])) 68))] ++
    [
    (.eval (.call 3 [(.lend (.Owner (9, [])))]) (.store (.Owner (3, [])) 69)),
    (.eval (.call 9 [(.lend (.Owner (3, [])))]) (.test 70 75)),
    (.openRegion .block 71),
    (.declare 4 72),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd, .Fst, .Snd])))) (.store (.Owner (4, [])) 73)),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (0, [])) 74)),
    (.fallTo 75),
    (.declare 5 76),
    (.declare 10 77),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (10, [])) 78)),
    (.eval (.call 0 [(.lend (.Owner (10, [])))]) (.store (.Owner (5, [])) 79)),
    (.declare 6 80),
    (.declare 11 81),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))) (.store (.Owner (11, [])) 82)),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (11, [.Snd, .Fst])) 83)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (11, [.Snd, .Snd])) 84)),
    (.eval (.call 2 [(.takeMove (11, []))]) (.store (.Owner (6, [])) 85))] ++
    [
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (0, [])) 86)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 87),
    (.perform (.last 7) 88),
    (.perform (.last 8) 89),
    (.perform (.last 9) 90),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgStaticText.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [],
    row 6 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 7 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 14 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 8 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 15 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 19 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [])],
    row 9 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 16 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 20 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 3)])]] ++
    [
    row 10 [off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 17 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])],
    row 21 [off, (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off)))), (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] [((.lOpen .block), [(.retireLocal 3)])],
    row 11 [off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 18 [off, (.record off (.record hole (.record off (.record off off)))), (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [])],
    row 12 [off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 13 [off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), (.record off (.record hole (.record off (.record off off)))), (.record off (.record hole (.record off (.record off off))))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 22 [(.record onBit (.record onBit onBit))] [],
    row 23 [(.record onBit (.record onBit onBit))] [((.lOpen .block), [])]],
    [
    row 24 [off, (.record off (.record (.record off off) hole))] [],
    row 25 [off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [])],
    row 26 [off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1)])],
    row 27 [off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1)])],
    row 32 [off, (.record off (.record (.record off off) hole))] [((.lOpen .block), [(.retireLocal 1)])],
    row 28 [off, (.record off (.record (.record off off) hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 33 [off, (.record off (.record (.record off off) hole))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 29 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 34 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 30 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 35 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 31 [off, (.record onBit (.record (.record onBit onBit) (.unit true)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 36 [off, off, hole, (.record off (.record (.record off off) hole)), off, off, off, off, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [],
    row 37 [off, off, hole, (.record off (.record (.record off off) hole)), off, off, off, off, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [])],
    row 38 [off, off, hole, (.record off (.record (.record off off) hole)), off, off, off, off, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 39 [onBit, off, hole, (.record off (.record (.record off off) hole)), off, off, off, off, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 0)])],
    row 40 [onBit, off, hole, (.record off (.record (.record off off) hole)), off, off, off, off, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, off, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, off, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 61 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 50 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (8, [.Snd, .Snd]))))], [(7, [.Fst])]), []),
    row 60 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 67 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), off, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (8, [.Snd, .Snd])))), (8, (.loan (.loc (8, [.Snd, .Snd]))))], [(8, [.Snd, .Fst]), (7, [.Fst])]), []),
    row 68 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (8, [.Snd, .Snd])))), (8, (.loan (.loc (8, [.Snd, .Snd])))), (9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd]), (8, [.Snd, .Fst]), (7, [.Fst])]), []),
    row 69 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 54 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])] (([(7, (.loan (.loc (8, [.Snd, .Snd])))), (8, (.loan (.loc (8, [.Snd, .Snd])))), (9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd]), (8, [.Snd, .Fst]), (7, [.Fst])]), []),
    row 70 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])] (([(8, (.loan (.loc (8, [.Snd, .Snd])))), (9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd]), (8, [.Snd, .Fst])]), []),
    row 71 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 76 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])] (([(9, (.loan (.loc (8, [.Snd, .Snd]))))], [(9, [.Snd, .Snd])]), []),
    row 72 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 77 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 57 [onBit, onBit, hole, (.record off (.record (.record off off) hole)), off, off, off, onBit, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), off, off, (.record off (.record off off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 8)]), ((.lOpen (.iter 43 43)), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 73 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), onBit, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 78 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 74 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), onBit, off, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, off, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 79 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 80 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 81 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 82 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 83 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 84 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, off, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record onBit (.record onBit onBit))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 85 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 86 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 87 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 88 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 89 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])],
    row 90 [onBit, onBit, hole, (.record onBit (.record (.record onBit onBit) (.unit true))), off, onBit, onBit, onBit, (.record off (.record hole (.record off (.record off off)))), onBit, onBit, (.record off (.record off off))] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 9), (.retireLocal 3), (.retireLocal 7), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 91 [off, onBit] []],
    [
    row 92 [(.record off (.record hole (.record off (.record off off))))] []],
    [
    row 93 [off] []],
    [
    row 94 [off, off] []],
    [
    row 95 [(.record off (.record (.record off off) hole))] []]] := by rfl

theorem request_eq : request OgStaticText.ifc OgStaticText.own OgStaticText.ph OgStaticText.main_rows
    OgStaticText.start OgStaticText.result OgStaticText.after := rfl

theorem verdict_type : validate11 OgStaticText.g OgStaticText.ifc OgStaticText.own OgStaticText.ph
    OgStaticText.evidence 0 OgStaticText.start OgStaticText.main_rows OgStaticText.result OgStaticText.after = true :=
  OgStaticText.verdict

end Core0.OgStaticText.Contracts

namespace Core0.OgStaticTextBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgStaticTextBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, (.record intT intT), intT]), 8),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) []), 22),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 23),
    ((OgSpec.descriptor [] (.owned intT) []), 24)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (120 : Int)))) (.store (.Owner (1, [])) 4)),
    (.eval (.call 2 [(.lend (.Via 0 [])), (.lend (.Owner (1, [])))]) (.ignore 5)),
    (.declare 2 6),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 11)),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (0, []) []) 14),
    (.declare 2 15),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [.Fst])) 16)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [.Snd])) 17))] ++
    [
    (.perform (.touch 1) 18),
    (.perform (.inspect (.copyInt (.Owner (2, [.Snd])))) 19),
    (.perform (.last 1) 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgStaticTextBad.evidence = [
    [
    row 1 [off, off, off] [],
    row 2 [off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 7 [off, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 8 [off, hole, (.record off off), off] [],
    row 9 [off, hole, (.record off off), off] [((.lOpen .block), [])],
    row 10 [off, hole, (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 11 [off, hole, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [off, hole, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 13 [onBit, hole, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 14 [onBit, hole, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 15 [onBit, hole, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 16 [onBit, hole, (.record onBit off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 22 [off, off] []],
    [
    row 23 [off] []],
    [
    row 24 [] []]] := by rfl

theorem request_eq : request OgStaticTextBad.ifc OgStaticTextBad.own OgStaticTextBad.ph OgStaticTextBad.main_rows
    OgStaticTextBad.start OgStaticTextBad.result OgStaticTextBad.after := rfl

theorem verdict_type : validate11 OgStaticTextBad.g OgStaticTextBad.ifc OgStaticTextBad.own OgStaticTextBad.ph
    OgStaticTextBad.evidence 0 OgStaticTextBad.start OgStaticTextBad.main_rows OgStaticTextBad.result OgStaticTextBad.after = false :=
  OgStaticTextBad.verdict

end Core0.OgStaticTextBad.Contracts

namespace Core0.OgStoreHeld.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgStoreHeld.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, unitT, intT, intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, unitT, intT]), 24),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT, intT]), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 67),
    ((OgSpec.descriptor [] (.owned intT) []), 68),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 69),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 70)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 4 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 8)),
    (.declare 2 9),
    (.eval (.call 5 []) (.store (.Owner (2, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 12 22)),
    (.openRegion .block 13),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Via 1 []))]) (.test 14 20)),
    (.openRegion .block 15),
    (.declare 5 16),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 17))] ++
    [
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (5, [])) 18)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeMove (5, []))]) (.ignore 19)),
    (.fallTo 20),
    (.fallTo 21),
    .continueLoop,
    (.fallTo 23),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 25),
    (.declare 4 26),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 27)),
    (.declare 2 28),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 29)),
    (.openRegion (.iter 29 29) 30),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 31 35)),
    (.openRegion .block 32),
    (.eval (.call 4 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (2, [])) 33)),
    (.fallTo 34)] ++
    [
    .continueLoop,
    (.fallTo 36),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 38),
    (.declare 0 39),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 40)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (3 : Int)))]) (.ignore 41)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (7 : Int)))]) (.ignore 42)),
    (.declare 1 43),
    (.eval (.atom (.lit (.int (6 : Int)))) (.store (.Owner (1, [])) 44)),
    (.declare 2 45),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (2, [])) 46)),
    (.declare 5 47),
    (.declare 4 48),
    (.borrow .Shared (.Owner (0, [])) 49),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (4, [])) 50)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 51))] ++
    [
    (.endChild 52),
    (.fallTo 53),
    (.eval (.atom (.move (5, []))) (.store (.Owner (0, [])) 54)),
    (.declare 3 55),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (3, [])) 56)),
    (.declare 7 57),
    (.declare 6 58),
    (.borrow .Shared (.Owner (0, [])) 59),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.store (.Owner (6, [])) 60)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 61)),
    (.endChild 62),
    (.fallTo 63),
    (.eval (.atom (.move (7, []))) (.store (.Owner (3, [])) 64)),
    (.eval (.call 6 [(.lend (.Owner (0, [])))]) (.ignore 65)),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 66),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgStoreHeld.evidence = [
    [
    row 1 [off, off, off] [],
    row 2 [off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [off, off, off, hole, off, off] [],
    row 6 [off, off, off, hole, off, off] [((.lOpen .block), [])],
    row 7 [off, off, off, hole, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 8 [off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 9 [off, off, off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 10 [off, off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 11 [off, off, onBit, hole, onBit, off] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 12 [off, off, onBit, hole, onBit, off] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 22 [off, off, onBit, hole, onBit, off] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 13 [off, off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]] ++
    [
    row 23 [off, off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 14 [off, off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 20 [off, off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 15 [off, off, onBit, hole, onBit, off] [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 21 [off, off, onBit, hole, onBit, off] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 16 [off, off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 17 [off, off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 18 [off, off, onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 19 [off, off, onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]],
    [
    row 24 [off, off, off, hole, off] [],
    row 25 [off, off, off, hole, off] [((.lOpen .block), [])],
    row 26 [off, off, off, hole, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 27 [off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 28 [off, off, off, hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 29 [off, off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 30 [off, off, onBit, hole, onBit] [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 31 [off, off, onBit, hole, onBit] [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 35 [off, off, onBit, hole, onBit] [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 32 [off, off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]] ++
    [
    row 36 [off, off, onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 33 [off, off, onBit, hole, onBit] [((.lOpen .block), []), ((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])],
    row 34 [off, off, onBit, hole, onBit] [((.lOpen (.iter 29 29)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)])]],
    [
    row 37 [off, off, off, off, off, off, off, off] [],
    row 38 [off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 39 [off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 40 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 41 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 42 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 43 [onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 47 [onBit, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, onBit, off, off, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, onBit, off, onBit, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, onBit, off, onBit, onBit, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, onBit, off, onBit, onBit, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, onBit, onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 57 [onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, onBit, onBit, onBit, off, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, onBit, onBit, onBit, off, onBit, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, onBit, onBit, onBit, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, onBit, onBit, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, onBit, onBit, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, onBit, onBit, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 7), (.retireLocal 3), (.retireLocal 4), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 67 [off, off] []],
    [
    row 68 [] []],
    [
    row 69 [off] []],
    [
    row 70 [off, onBit] []]] := by rfl

theorem request_eq : request OgStoreHeld.ifc OgStoreHeld.own OgStoreHeld.ph OgStoreHeld.main_rows
    OgStoreHeld.start OgStoreHeld.result OgStoreHeld.after := rfl

theorem verdict_type : validate11 OgStoreHeld.g OgStoreHeld.ifc OgStoreHeld.own OgStoreHeld.ph
    OgStoreHeld.evidence 0 OgStoreHeld.start OgStoreHeld.main_rows OgStoreHeld.result OgStoreHeld.after = true :=
  OgStoreHeld.verdict

end Core0.OgStoreHeld.Contracts

namespace Core0.OgStoreHeldBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgStoreHeldBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 5),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, intT, intT, intT]), 13),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 39),
    ((OgSpec.descriptor [] (.owned intT) []), 40)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 8)),
    (.eval (.call 5 [(.lend (.Via 1 [])), (.takeLiteral (.int (0 : Int)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.ignore 11)),
    (.fallTo 12),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 14),
    (.declare 2 15),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 16)),
    (.declare 0 17)] ++
    [
    (.eval (.call 7 []) (.store (.Owner (0, [])) 18)),
    (.perform (.watch 1 (0, []) []) 19),
    (.declare 6 20),
    (.declare 3 21),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (3, [])) 22)),
    (.declare 4 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [])) 24)),
    (.declare 5 25),
    (.perform (.touch 1) 26),
    (.borrow .Shared (.Owner (0, [])) 27),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 28)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (6, [])) 29)),
    (.endChild 30),
    (.fallTo 31),
    (.eval (.atom (.move (6, []))) (.store (.Owner (0, [])) 32)),
    (.perform (.touch 1) 33),
    (.perform (.last 1) 34)] ++
    [
    (.perform (.last 1) 35),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgStoreHeldBad.evidence = [
    [
    row 1 [off, off, off] [],
    row 2 [off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [off, off, off] [],
    row 6 [off, off, off] [((.lOpen .block), [])],
    row 7 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 12 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 10 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 11 [off, off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 13 [off, hole, off, off, off, off, off] [],
    row 14 [off, hole, off, off, off, off, off] [((.lOpen .block), [])],
    row 15 [off, hole, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 16 [off, hole, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 17 [off, hole, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 18 [onBit, hole, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 19 [onBit, hole, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 20 [onBit, hole, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 21 [onBit, hole, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 22 [onBit, hole, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 23 [onBit, hole, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 24 [onBit, hole, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 25 [onBit, hole, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 26 [onBit, hole, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 27 [onBit, hole, onBit, onBit, onBit, off, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 28 [onBit, hole, onBit, onBit, onBit, onBit, off] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 29 [onBit, hole, onBit, onBit, onBit, onBit, onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 30 [onBit, hole, onBit, onBit, onBit, onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 31 [onBit, hole, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 36 [off, off] []],
    [
    row 37 [off] []],
    [
    row 38 [off, onBit] []],
    [
    row 39 [off] []],
    [
    row 40 [] []]] := by rfl

theorem request_eq : request OgStoreHeldBad.ifc OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.main_rows
    OgStoreHeldBad.start OgStoreHeldBad.result OgStoreHeldBad.after := rfl

theorem verdict_type : validate11 OgStoreHeldBad.g OgStoreHeldBad.ifc OgStoreHeldBad.own OgStoreHeldBad.ph
    OgStoreHeldBad.evidence 0 OgStoreHeldBad.start OgStoreHeldBad.main_rows OgStoreHeldBad.result OgStoreHeldBad.after = false :=
  OgStoreHeldBad.verdict

end Core0.OgStoreHeldBad.Contracts

namespace Core0.OgStrName.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgStrName.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 17),
    ((OgSpec.descriptor [] (.owned intT) []), 18),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 19)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 2 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 8)),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.perform (.watch 1 (0, []) []) 11),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.ignore 12)),
    (.perform (.touch 1) 13),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 14)),
    (.perform (.last 1) 15),
    (.perform (.last 1) 16),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgStrName.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])],
    row 3 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 5 [off, hole, off] [],
    row 6 [off, hole, off] [((.lOpen .block), [])],
    row 7 [off, hole, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 8 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 9 [off, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 10 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 11 [onBit, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 17 [off] []],
    [
    row 18 [] []],
    [
    row 19 [off] []]] := by rfl

theorem request_eq : request OgStrName.ifc OgStrName.own OgStrName.ph OgStrName.main_rows
    OgStrName.start OgStrName.result OgStrName.after := rfl

theorem verdict_type : validate11 OgStrName.g OgStrName.ifc OgStrName.own OgStrName.ph
    OgStrName.evidence 0 OgStrName.start OgStrName.main_rows OgStrName.result OgStrName.after = false :=
  OgStrName.verdict

end Core0.OgStrName.Contracts

namespace Core0.OgStrParam.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgStrParam.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT, intT, intT, intT, intT]), 8),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 35),
    ((OgSpec.descriptor [] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 37)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.declare 2 4),
    (.declare 3 5),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Via 0 []))]))]) (.store (.Owner (3, [])) 6)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 7)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 9),
    (.declare 3 10),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 11)),
    (.declare 0 12),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 13)),
    (.perform (.watch 1 (3, []) []) 14),
    (.declare 4 15),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [])) 16)),
    (.perform (.touch 1) 17)] ++
    [
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))]) (.ignore 18)),
    (.perform (.last 1) 19),
    (.declare 5 20),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (5, [])) 21)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (5, [])))]) (.ignore 22)),
    (.declare 2 23),
    (.declare 6 24),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (6, [])) 25)),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 26)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 27),
    (.eval (.call 6 [(.lend (.Owner (0, [])))]) (.ignore 28)),
    (.declare 7 29),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (7, [])) 30)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (7, [])))]) (.ignore 31)),
    (.perform (.last 1) 32),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgStrParam.evidence = [
    [
    row 1 [off, off, off, off] [],
    row 2 [off, off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off, off] [((.lOpen .block), [])],
    row 4 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 6 [off, off, off, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 7 [off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]],
    [
    row 8 [off, hole, off, off, off, off, off, off] [],
    row 9 [off, hole, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 10 [off, hole, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 11 [off, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 12 [off, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 13 [onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 14 [onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 15 [onBit, hole, off, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 16 [onBit, hole, off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 17 [onBit, hole, off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])] ++
    [
    row 18 [onBit, hole, off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])] (([(1, (.loan (.loc (3, []))))], [(1, [])]), []),
    row 19 [onBit, hole, off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 20 [onBit, hole, off, onBit, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 21 [onBit, hole, off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 22 [onBit, hole, off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 23 [onBit, hole, off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 24 [onBit, hole, off, onBit, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 25 [onBit, hole, off, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 26 [onBit, hole, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 27 [onBit, hole, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 28 [onBit, hole, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 29 [onBit, hole, onBit, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 30 [onBit, hole, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 31 [onBit, hole, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])],
    row 32 [onBit, hole, onBit, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]],
    [
    row 33 [off] []],
    [
    row 34 [onBit] []],
    [
    row 35 [off, off] []],
    [
    row 36 [] []],
    [
    row 37 [off] []]] := by rfl

theorem request_eq : request OgStrParam.ifc OgStrParam.own OgStrParam.ph OgStrParam.main_rows
    OgStrParam.start OgStrParam.result OgStrParam.after := rfl

theorem verdict_type : validate11 OgStrParam.g OgStrParam.ifc OgStrParam.own OgStrParam.ph
    OgStrParam.evidence 0 OgStrParam.start OgStrParam.main_rows OgStrParam.result OgStrParam.after = true :=
  OgStrParam.verdict

end Core0.OgStrParam.Contracts

namespace Core0.OgStrResult.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgStrResult.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.view .Shared intT (.default false)) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 3),
    ((OgSpec.descriptor [] (.owned intT) []), 15),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 16)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.returnView 0 []),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 8)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.ignore 13)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgStrResult.evidence = [
    [
    row 1 [off, off] [],
    row 2 [off, off] [((.lOpen .block), [])]],
    [
    row 3 [off, off] [],
    row 4 [off, off] [((.lOpen .block), [])],
    row 5 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 6 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 7 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 8 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [onBit, onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 9 [onBit, onBit] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [onBit, onBit] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 10 [onBit, onBit] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (0, []))), (.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 11 [onBit, onBit] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 14 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 15 [] []],
    [
    row 16 [off] []]] := by rfl

theorem request_eq : request OgStrResult.ifc OgStrResult.own OgStrResult.ph OgStrResult.main_rows
    OgStrResult.start OgStrResult.result OgStrResult.after := rfl

theorem verdict_type : validate11 OgStrResult.g OgStrResult.ifc OgStrResult.own OgStrResult.ph
    OgStrResult.evidence 0 OgStrResult.start OgStrResult.main_rows OgStrResult.result OgStrResult.after = true :=
  OgStrResult.verdict

end Core0.OgStrResult.Contracts

namespace Core0.OgTakeLiteral.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTakeLiteral.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, (.record intT (.record unitT (.record intT (.record intT intT))))), (.byTake, intT), (.byTake, (.record intT intT)), (.byTake, intT)] (.owned intT) [intT, intT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) [intT]), 29),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT, intT]), 39),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT]), 53),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 61),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT (.record intT intT)))))] (.owned intT) []), 62),
    ((OgSpec.descriptor [] (.owned intT) []), 63),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record unitT (.record intT (.record intT intT)))))] (.owned unitT) []), 64),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 65),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 66),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 67),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 68),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 69)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 7 3),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [.Fst])))]) (.store (.Owner (7, [])) 6)),
    (.fallTo 28),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.test 8 15)),
    (.openRegion .block 9),
    (.declare 4 10),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (4, [])) 11)),
    (.declare 8 12),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (8, [])) 13)),
    (.eval (.call 4 [(.lend (.Owner (8, []))), (.lend (.Owner (2, [.Snd])))]) (.store (.Owner (7, [])) 14)),
    (.fallTo 28),
    (.openRegion .block 16),
    (.declare 5 17)] ++
    [
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Snd, .Fst])))) (.store (.Owner (5, [])) 18)),
    (.declare 6 19),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (6, [])) 20)),
    (.eval (.call 4 [(.lend (.Owner (6, []))), (.lend (.Owner (3, [])))]) (.test 21 24)),
    (.openRegion .block 22),
    (.eval (.atom (.copyInt (.Owner (5, [])))) (.store (.Owner (7, [])) 23)),
    (.fallTo 27),
    (.openRegion .block 25),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (7, [])) 26)),
    (.fallTo 27),
    (.fallTo 28),
    (.eval (.atom (.move (7, []))) .give),
    (.openRegion .block 30),
    (.declare 1 31),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) (.test 32 35)),
    (.openRegion .block 33),
    (.eval (.atom (.copyInt (.Owner (0, [.Fst])))) (.store (.Owner (1, [])) 34))] ++
    [
    (.fallTo 38),
    (.openRegion .block 36),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 37)),
    (.fallTo 38),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 40),
    (.declare 5 41),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 42)),
    (.declare 2 43),
    (.eval (.call 6 []) (.store (.Owner (2, [])) 44)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))))))]) (.ignore 45)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.record (.int (2 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (3 : Int)) (.int (1 : Int)))))))]) (.ignore 46)),
    (.declare 3 47),
    (.eval (.call 0 [(.takeLiteral (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (2 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))))), (.takeExpr (.call 9 [(.takeExpr (.call 8 [(.lend (.Owner (5, []))), (.takeLiteral (.int (2 : Int)))])), (.takeLiteral (.int (1 : Int)))])), (.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int)))), (.takeExpr (.call 10 [(.takeExpr (.call 8 [(.lend (.Via 1 [])), (.takeLiteral (.int (3 : Int)))]))]))]) (.store (.Owner (3, [])) 48)),
    (.declare 4 49),
    (.eval (.call 0 [(.takeLiteral (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int))))))), (.takeExpr (.call 11 [(.lend (.Via 1 []))])), (.takeLiteral (.record (.int (0 : Int)) (.int (0 : Int)))), (.takeExpr (.call 8 [(.lend (.Via 1 [])), (.takeLiteral (.int (2 : Int)))]))]) (.store (.Owner (4, [])) 50)),
    (.declare 6 51)] ++
    [
    (.eval (.call 9 [(.takeExpr (.call 9 [(.takeExpr (.call 4 [(.lend (.Owner (3, []))), (.lend (.Owner (4, [])))])), (.takeExpr (.call 10 [(.takeExpr (.call 11 [(.lend (.Owner (2, [])))]))]))])), (.takeExpr (.call 1 [(.takeLiteral (.record (.int (4 : Int)) (.int (1 : Int))))]))]) (.store (.Owner (6, [])) 52)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.call 6 []) (.store (.Owner (0, [])) 56)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.int (5 : Int)))]) (.ignore 57)),
    (.declare 1 58),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 59)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 60)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTakeLiteral.evidence = [
    [
    row 1 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [],
    row 2 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [])],
    row 3 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 4 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 7 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 5 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])],
    row 8 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 15 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 6 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])],
    row 9 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])]] ++
    [
    row 16 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)])],
    row 28 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 7)])],
    row 10 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 17 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 11 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 18 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 12 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 19 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 13 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, onBit, off, off, off, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 20 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]] ++
    [
    row 14 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, onBit, off, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 21 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 24 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 22 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 25 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 23 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 26 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])],
    row 27 [(.record onBit (.record (.unit true) (.record onBit (.record onBit onBit)))), onBit, (.record onBit onBit), onBit, off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)])]],
    [
    row 29 [(.record onBit onBit), off] [],
    row 30 [(.record onBit onBit), off] [((.lOpen .block), [])],
    row 31 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 32 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 35 [(.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 33 [(.record onBit onBit), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 36 [(.record onBit onBit), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 34 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 37 [(.record onBit onBit), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 38 [(.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 39 [off, off, off, off, off, off, off] [],
    row 40 [off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 41 [off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 42 [off, off, off, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 43 [off, off, off, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])],
    row 44 [off, off, onBit, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])],
    row 45 [off, off, onBit, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])],
    row 46 [off, off, onBit, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5)])],
    row 47 [off, off, onBit, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])],
    row 48 [off, off, onBit, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]] ++
    [
    row 49 [off, off, onBit, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])],
    row 50 [off, off, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])],
    row 51 [off, off, onBit, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])],
    row 52 [off, off, onBit, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 5)])]],
    [
    row 53 [off, off] [],
    row 54 [off, off] [((.lOpen .block), [])],
    row 55 [off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 57 [onBit, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 58 [onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 61 [off, off] []],
    [
    row 62 [(.record off (.record hole (.record off (.record off off))))] []],
    [
    row 63 [] []],
    [
    row 64 [off, (.record onBit (.record (.unit true) (.record onBit (.record onBit onBit))))] []],
    [
    row 65 [off, onBit] []],
    [
    row 66 [onBit, onBit] []],
    [
    row 67 [onBit] []],
    [
    row 68 [off] []],
    [
    row 69 [off, onBit] []]] := by rfl

theorem request_eq : request OgTakeLiteral.ifc OgTakeLiteral.own OgTakeLiteral.ph OgTakeLiteral.main_rows
    OgTakeLiteral.start OgTakeLiteral.result OgTakeLiteral.after := rfl

theorem verdict_type : validate11 OgTakeLiteral.g OgTakeLiteral.ifc OgTakeLiteral.own OgTakeLiteral.ph
    OgTakeLiteral.evidence 0 OgTakeLiteral.start OgTakeLiteral.main_rows OgTakeLiteral.result OgTakeLiteral.after = true :=
  OgTakeLiteral.verdict

end Core0.OgTakeLiteral.Contracts

namespace Core0.OgTakeLiteralBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgTakeLiteralBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) [intT]), 3),
    ((OgSpec.descriptor [] (.owned intT) [intT, intT, intT]), 7),
    ((OgSpec.descriptor [] (.owned unitT) []), 15),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 18),
    ((OgSpec.descriptor [] (.owned intT) []), 19),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 20),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 21)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (0, [])))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 4 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 10)),
    (.declare 1 11),
    (.eval (.call 1 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.call 7 [(.takeExpr (.call 0 [(.takeExpr (.call 7 [(.takeExpr (.call 6 [(.takeExpr (.call 4 [(.lend (.Owner (0, [])))]))])), (.takeLiteral (.int (1 : Int)))]))])), (.takeExpr (.call 4 [(.lend (.Owner (1, [])))]))]) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 16),
    (.eval (.call 2 []) (.ignore 17))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgTakeLiteralBad.evidence = [
    [
    row 1 [onBit] [],
    row 2 [onBit] [((.lOpen .block), [])]],
    [
    row 3 [onBit, off] [],
    row 4 [onBit, off] [((.lOpen .block), [])],
    row 5 [onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [onBit, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 7 [off, off, off] [],
    row 8 [off, off, off] [((.lOpen .block), [])],
    row 9 [off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 12 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 13 [off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 15 [] [],
    row 16 [] [((.lOpen .block), [])],
    row 17 [] [((.lOpen .block), [])]],
    [
    row 18 [off] []],
    [
    row 19 [] []],
    [
    row 20 [onBit] []],
    [
    row 21 [onBit, onBit] []]] := by rfl

theorem request_eq : request OgTakeLiteralBad.ifc OgTakeLiteralBad.own OgTakeLiteralBad.ph OgTakeLiteralBad.main_rows
    OgTakeLiteralBad.start OgTakeLiteralBad.result OgTakeLiteralBad.after := rfl

theorem verdict_type : validate11 OgTakeLiteralBad.g OgTakeLiteralBad.ifc OgTakeLiteralBad.own OgTakeLiteralBad.ph
    OgTakeLiteralBad.evidence 0 OgTakeLiteralBad.start OgTakeLiteralBad.main_rows OgTakeLiteralBad.result OgTakeLiteralBad.after = false :=
  OgTakeLiteralBad.verdict

end Core0.OgTakeLiteralBad.Contracts
