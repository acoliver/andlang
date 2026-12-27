import Pilot.BackfillOgElementMatchCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgElementMatch.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementMatch.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, unitT, intT, (.record intT intT), intT, intT, (.record intT (.record (.record intT intT) (.record intT (.record (.record intT intT) intT)))), (.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) [intT, intT, intT, intT, (.record intT intT), intT, (.record intT (.record (.record intT intT) (.record intT (.record (.record intT intT) intT))))]), 30),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT, (.record intT intT), intT, (.record intT (.record (.record intT intT) (.record intT (.record (.record intT intT) intT))))]), 63),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT, intT, intT, intT, intT, intT]), 87),
    ((OgSpec.descriptor [] (.owned intT) []), 116),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record (.record intT intT) (.record intT (.record (.record intT intT) intT))))) []), 117),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) (.record intT (.record (.record intT intT) intT)))))] (.owned intT) []), 118),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 119),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 120),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 121),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 122),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 123),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record intT intT) (.record intT (.record (.record intT intT) intT)))))] (.owned unitT) []), 124),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 125),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 126)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 8 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (8, [])) 4)),
    (.declare 4 5),
    (.eval (.call 4 []) (.store (.Owner (4, [])) 6)),
    (.declare 6 7),
    (.eval (.atom (.copyInt (.Via 2 []))) (.store (.Owner (6, [])) 8)),
    (.declare 9 9),
    (.eval (.atom (.copyInt (.Via 3 []))) (.store (.Owner (9, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 10 [(.lend (.Owner (6, []))), (.lend (.Owner (9, [])))]) (.test 12 28)),
    (.openRegion .block 13),
    (.declare 10 14),
    (.eval (.call 5 [(.lend (.Owner (8, [])))]) (.store (.Owner (10, [])) 15)),
    (.eval (.call 6 [(.lend (.Owner (10, [])))]) (.test 16 25)),
    (.openRegion .block 17)] ++
    [
    (.declare 7 18),
    (.eval (.call 7 [(.lend (.Owner (10, [.Snd, .Fst])))]) (.store (.Owner (7, [])) 19)),
    (.declare 11 20),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (11, [])) 21)),
    (.eval (.atom (.copyInt (.Owner (7, [.Fst])))) (.store (.Owner (11, [.Fst])) 22)),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd])))) (.store (.Owner (11, [.Snd])) 23)),
    (.eval (.call 8 [(.lend (.Owner (4, []))), (.takeMove (11, []))]) (.ignore 24)),
    (.fallTo 25),
    (.fallTo 26),
    (.eval (.call 9 [(.lend (.Owner (6, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (6, [])) 27)),
    .continueLoop,
    (.fallTo 29),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 31),
    (.declare 1 32),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 33)),
    (.declare 2 34)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 35)),
    (.declare 3 36),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 37)),
    (.openRegion (.iter 37 37) 38),
    (.eval (.call 9 [(.lend (.Owner (3, []))), (.takeExpr (.call 11 [(.lend (.Owner (1, [])))]))]) (.test 39 61)),
    (.openRegion .block 40),
    (.declare 7 41),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 42)),
    (.eval (.call 6 [(.lend (.Owner (7, [])))]) (.test 43 48)),
    (.openRegion .block 44),
    (.declare 4 45),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd, .Snd, .Fst])))) (.store (.Owner (4, [])) 46)),
    (.eval (.call 10 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (2, [])) 47)),
    (.fallTo 58),
    (.eval (.call 6 [(.lend (.Owner (7, [])))]) (.test 49 56)),
    (.openRegion .block 50),
    (.declare 5 51)] ++
    [
    (.eval (.call 7 [(.lend (.Owner (7, [.Snd, .Snd, .Snd, .Fst])))]) (.store (.Owner (5, [])) 52)),
    (.declare 6 53),
    (.eval (.atom (.copyInt (.Owner (7, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (6, [])) 54)),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 9 [(.lend (.Owner (6, []))), (.takeExpr (.call 11 [(.lend (.Owner (5, [.Fst])))]))]))]) (.store (.Owner (2, [])) 55)),
    (.fallTo 58),
    (.openRegion .block 57),
    (.fallTo 58),
    (.eval (.call 9 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 59)),
    (.fallTo 60),
    .continueLoop,
    (.fallTo 62),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 64),
    (.declare 1 65),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 66)),
    (.eval (.call 12 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (2 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.record (.record (.int (3 : Int)) (.int (0 : Int))) (.int (1 : Int)))))))]) (.ignore 67)),
    (.declare 2 68)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 69)),
    (.declare 3 70),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 71)),
    (.eval (.call 13 [(.takeExpr (.call 11 [(.lend (.Via 0 []))])), (.takeLiteral (.int (1 : Int)))]) (.test 72 86)),
    (.declare 6 73),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (6, [])) 74)),
    (.eval (.call 6 [(.lend (.Owner (6, [])))]) (.test 75 86)),
    (.openRegion .block 76),
    (.declare 4 77),
    (.eval (.call 7 [(.lend (.Owner (6, [.Snd, .Snd, .Snd, .Fst])))]) (.store (.Owner (4, [])) 78)),
    (.declare 5 79),
    (.eval (.atom (.copyInt (.Owner (6, [.Snd, .Snd, .Snd, .Snd])))) (.store (.Owner (5, [])) 80)),
    (.eval (.call 9 [(.lend (.Owner (5, []))), (.takeLiteral (.int (0 : Int)))]) (.test 81 85)),
    (.openRegion .block 82),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 11 [(.lend (.Owner (4, [.Fst])))]))]) (.store (.Owner (2, [])) 83)),
    (.fallTo 84),
    (.fallTo 86)] ++
    [
    (.fallTo 86),
    (.eval (.atom (.copyInt (.Owner (2, [])))) .give),
    (.openRegion .block 88),
    (.declare 0 89),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 90)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (0 : Int)) (.record (.record (.int (1 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int)))))))]) (.ignore 91)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (4 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int)))))))]) (.ignore 92)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (2 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.record (.record (.int (2 : Int)) (.int (0 : Int))) (.int (5 : Int)))))))]) (.ignore 93)),
    (.declare 1 94),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 95)),
    (.eval (.call 12 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (4 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int)))))))]) (.ignore 96)),
    (.eval (.call 12 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (2 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.record (.record (.int (2 : Int)) (.int (0 : Int))) (.int (5 : Int)))))))]) (.ignore 97)),
    (.declare 2 98),
    (.eval (.call 13 [(.takeExpr (.call 1 [(.takeMove (1, []))])), (.takeExpr (.call 2 [(.lend (.Owner (0, [])))]))]) (.store (.Owner (2, [])) 99)),
    (.declare 3 100),
    (.eval (.call 4 []) (.store (.Owner (3, [])) 101)),
    (.declare 5 102)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 103)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (5, [])) 104)),
    (.eval (.call 14 [(.lend (.Owner (3, []))), (.takeMove (5, []))]) (.ignore 105)),
    (.declare 4 106),
    (.declare 6 107),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 108)),
    (.declare 7 109),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (7, [])) 110)),
    (.declare 8 111),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (8, [])) 112)),
    (.eval (.call 0 [(.lend (.Owner (3, []))), (.lend (.Owner (6, []))), (.lend (.Owner (7, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (4, [])) 113)),
    (.eval (.call 11 [(.lend (.Owner (4, [])))]) (.ignore 114)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 115),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int)))))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementMatch.evidence = [
    [
    row 1 [off, off, off, off, off, hole, off, (.record off off), off, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [],
    row 2 [off, off, off, off, off, hole, off, (.record off off), off, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [])],
    row 3 [off, off, off, off, off, hole, off, (.record off off), off, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 8)])],
    row 4 [off, off, off, off, off, hole, off, (.record off off), onBit, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 8)])],
    row 5 [off, off, off, off, off, hole, off, (.record off off), onBit, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8)])],
    row 6 [off, off, off, off, onBit, hole, off, (.record off off), onBit, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 8)])],
    row 7 [off, off, off, off, onBit, hole, off, (.record off off), onBit, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 8 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 9 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, off, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 10 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]] ++
    [
    row 11 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 12 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 28 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 13 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 29 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 14 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 15 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 16 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 25 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 17 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]] ++
    [
    row 26 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 18 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 27 [off, off, off, off, onBit, hole, onBit, (.record off off), onBit, onBit, (.record off (.record (.record off off) (.record off (.record (.record off off) off)))), (.record off off)] [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 19 [off, off, off, off, onBit, hole, onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 20 [off, off, off, off, onBit, hole, onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 21 [off, off, off, off, onBit, hole, onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 22 [off, off, off, off, onBit, hole, onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 23 [off, off, off, off, onBit, hole, onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])],
    row 24 [off, off, off, off, onBit, hole, onBit, (.record onBit onBit), onBit, onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit)))), (.record off off)] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 10)]), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 9), (.retireLocal 6), (.retireLocal 4), (.retireLocal 8)])]],
    [
    row 30 [onBit, off, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [],
    row 31 [onBit, off, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [])],
    row 32 [onBit, off, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 1)])],
    row 33 [off, onBit, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 1)])],
    row 34 [off, onBit, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 35 [off, onBit, onBit, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 36 [off, onBit, onBit, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 37 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 38 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 39 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 61 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 40 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), []), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 62 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 41 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 42 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 43 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 48 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 44 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 49 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 56 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 45 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 50 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 57 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 46 [off, onBit, onBit, onBit, onBit, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 51 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 58 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 47 [off, onBit, onBit, onBit, onBit, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 52 [off, onBit, onBit, onBit, off, (.record onBit onBit), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 59 [off, onBit, onBit, onBit, off, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 53 [off, onBit, onBit, onBit, off, (.record onBit onBit), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 60 [off, onBit, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 54 [off, onBit, onBit, onBit, off, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 55 [off, onBit, onBit, onBit, off, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 7)]), ((.lOpen (.iter 37 37)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 63 [off, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [],
    row 64 [off, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [])],
    row 65 [off, off, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 1)])],
    row 66 [off, onBit, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 1)])],
    row 67 [off, onBit, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 1)])],
    row 68 [off, onBit, off, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 69 [off, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 70 [off, onBit, onBit, off, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 71 [off, onBit, onBit, onBit, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 72 [off, onBit, onBit, onBit, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 86 [off, onBit, onBit, onBit, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 73 [off, onBit, onBit, onBit, (.record off off), off, (.record off (.record (.record off off) (.record off (.record (.record off off) off))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 74 [off, onBit, onBit, onBit, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 75 [off, onBit, onBit, onBit, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 86 [off, onBit, onBit, onBit, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 76 [off, onBit, onBit, onBit, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 77 [off, onBit, onBit, onBit, (.record off off), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 78 [off, onBit, onBit, onBit, (.record onBit onBit), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 79 [off, onBit, onBit, onBit, (.record onBit onBit), off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 80 [off, onBit, onBit, onBit, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 81 [off, onBit, onBit, onBit, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 85 [off, onBit, onBit, onBit, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 82 [off, onBit, onBit, onBit, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 83 [off, onBit, onBit, onBit, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 84 [off, onBit, onBit, onBit, (.record onBit onBit), onBit, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 87 [off, off, off, off, off, off, off, off, off] [],
    row 88 [off, off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 89 [off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 90 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 91 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 92 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 93 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 94 [onBit, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 95 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 96 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 97 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 98 [onBit, onBit, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 99 [onBit, off, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 100 [onBit, off, onBit, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 101 [onBit, off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 102 [onBit, off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 103 [onBit, off, onBit, onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 104 [off, off, onBit, onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 105 [off, off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 106 [off, off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 107 [off, off, onBit, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 108 [off, off, onBit, onBit, off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 109 [off, off, onBit, onBit, off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 110 [off, off, onBit, onBit, off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 111 [off, off, onBit, onBit, off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 112 [off, off, onBit, onBit, off, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 113 [off, off, onBit, onBit, onBit, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 114 [off, off, onBit, onBit, onBit, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 115 [off, off, onBit, onBit, onBit, off, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 116 [] []],
    [
    row 117 [off] []],
    [
    row 118 [(.record off (.record (.record off off) (.record off (.record (.record off off) off))))] []],
    [
    row 119 [(.record off off)] []],
    [
    row 120 [off, (.record onBit onBit)] []],
    [
    row 121 [off, onBit] []],
    [
    row 122 [off, off] []],
    [
    row 123 [off] []],
    [
    row 124 [off, (.record onBit (.record (.record onBit onBit) (.record onBit (.record (.record onBit onBit) onBit))))] []],
    [
    row 125 [onBit, onBit] []],
    [
    row 126 [off, onBit] []]] := by rfl

theorem request_eq : request OgElementMatch.ifc OgElementMatch.own OgElementMatch.ph OgElementMatch.main_rows
    OgElementMatch.start OgElementMatch.result OgElementMatch.after := rfl

theorem verdict_type : validate11 OgElementMatch.g OgElementMatch.ifc OgElementMatch.own OgElementMatch.ph
    OgElementMatch.evidence 0 OgElementMatch.start OgElementMatch.main_rows OgElementMatch.result OgElementMatch.after = true :=
  OgElementMatch.verdict

end Core0.OgElementMatch.Contracts

namespace Core0.OgElementMatchBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementMatchBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, (.record intT intT), (.record intT (.record (.record intT intT) intT)), intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT]), 17),
    ((OgSpec.descriptor [] (.owned intT) []), 22),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record (.record intT intT) intT)))] (.owned unitT) []), 23),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record (.record intT intT) intT))) []), 24),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record (.record intT intT) intT)))] (.owned intT) []), 25),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 26),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 28)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 4)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (0 : Int)) (.record (.record (.int (1 : Int)) (.int (0 : Int))) (.int (0 : Int)))))]) (.ignore 5)),
    (.declare 2 6),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 7)),
    (.declare 4 8),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 9)),
    (.eval (.call 5 [(.lend (.Owner (4, [])))]) (.test 10 16)),
    (.openRegion .block 11),
    (.declare 3 12),
    (.eval (.call 6 [(.lend (.Owner (4, [.Snd, .Fst])))]) (.store (.Owner (3, [])) 13)),
    (.declare 5 14),
    (.eval (.call 8 [(.lend (.Owner (3, [.Fst]))), (.takeExpr (.call 7 [(.lend (.Owner (2, [])))]))]) (.store (.Owner (5, [])) 15)),
    (.eval (.atom (.move (5, []))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.openRegion .block 18),
    (.declare 0 19),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (0, [])) 20)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.int (0 : Int))) (.int (0 : Int)))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementMatchBad.evidence = [
    [
    row 1 [off, off, off, (.record off off), (.record off (.record (.record off off) off)), off] [],
    row 2 [off, off, off, (.record off off), (.record off (.record (.record off off) off)), off] [((.lOpen .block), [])],
    row 3 [off, off, off, (.record off off), (.record off (.record (.record off off) off)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit, off, (.record off off), (.record off (.record (.record off off) off)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit, off, (.record off off), (.record off (.record (.record off off) off)), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit, off, (.record off off), (.record off (.record (.record off off) off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 7 [off, off, onBit, (.record off off), (.record off (.record (.record off off) off)), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 8 [off, off, onBit, (.record off off), (.record off (.record (.record off off) off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 17 [off] [],
    row 18 [off] [((.lOpen .block), [])],
    row 19 [off] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [onBit] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [onBit] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 22 [] []],
    [
    row 23 [off, (.record onBit (.record (.record onBit onBit) onBit))] []],
    [
    row 24 [off] []],
    [
    row 25 [(.record off (.record (.record off off) off))] []],
    [
    row 26 [(.record off off)] []],
    [
    row 27 [off] []],
    [
    row 28 [off, onBit] []]] := by rfl

theorem request_eq : request OgElementMatchBad.ifc OgElementMatchBad.own OgElementMatchBad.ph OgElementMatchBad.main_rows
    OgElementMatchBad.start OgElementMatchBad.result OgElementMatchBad.after := rfl

theorem verdict_type : validate11 OgElementMatchBad.g OgElementMatchBad.ifc OgElementMatchBad.own OgElementMatchBad.ph
    OgElementMatchBad.evidence 0 OgElementMatchBad.start OgElementMatchBad.main_rows OgElementMatchBad.result OgElementMatchBad.after = false :=
  OgElementMatchBad.verdict

end Core0.OgElementMatchBad.Contracts

namespace Core0.OgElementRead.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementRead.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, (.record intT intT), (.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [(.record intT intT), intT]), 21),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT intT), intT, intT, intT, intT, intT, intT, (.record intT intT), (.record intT (.record intT (.record unitT intT))), (.record intT intT), intT, intT]), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 71),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 72),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 73),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 74),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 75),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record intT (.record unitT intT))))] (.owned unitT) []), 76)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 6)),
    (.declare 2 7),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (0 : Int)))]) (.test 10 19)),
    (.openRegion .block 11),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 12)),
    (.declare 4 13),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 14)),
    (.eval (.atom (.copyInt (.Owner (3, [.Fst])))) (.store (.Owner (4, [.Fst])) 15)),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd])))) (.store (.Owner (4, [.Snd])) 16)),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 17))] ++
    [
    (.fallTo 18),
    .continueLoop,
    (.fallTo 20),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 22),
    (.declare 3 23),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 24)),
    (.declare 4 25),
    (.eval (.call 4 [(.lend (.Owner (3, [.Snd])))]) (.store (.Owner (4, [])) 26)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 28),
    (.declare 0 29),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 30)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int))))]) (.ignore 31)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeLiteral (.record (.int (3 : Int)) (.int (4 : Int))))]) (.ignore 32)),
    (.declare 1 33),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 34))] ++
    [
    (.declare 2 35),
    (.eval (.call 7 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 36)),
    (.declare 9 37),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (9, [])) 38)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (9, [.Fst])) 39)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (9, [.Snd])) 40)),
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeMove (9, []))]) (.ignore 41)),
    (.declare 3 42),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 43)),
    (.declare 4 44),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 45)),
    (.declare 5 46),
    (.eval (.call 3 []) (.store (.Owner (5, [])) 47)),
    (.declare 10 48),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int))))))) (.store (.Owner (10, [])) 49)),
    (.eval (.call 3 []) (.store (.Owner (10, [.Fst])) 50)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (10, [.Snd, .Snd, .Snd])) 51))] ++
    [
    (.eval (.call 8 [(.lend (.Owner (5, []))), (.takeMove (10, []))]) (.ignore 52)),
    (.declare 6 53),
    (.eval (.call 3 []) (.store (.Owner (6, [])) 54)),
    (.declare 11 55),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (11, [])) 56)),
    (.eval (.call 3 []) (.store (.Owner (11, [.Fst])) 57)),
    (.eval (.atom (.move (5, []))) (.store (.Owner (11, [.Snd])) 58)),
    (.eval (.call 6 [(.lend (.Owner (6, []))), (.takeMove (11, []))]) (.ignore 59)),
    (.declare 7 60),
    (.declare 12 61),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (12, [])) 62)),
    (.declare 13 63),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (13, [])) 64)),
    (.eval (.call 1 [(.lend (.Owner (6, []))), (.lend (.Owner (12, []))), (.lend (.Owner (13, [])))]) (.store (.Owner (7, [])) 65)),
    (.declare 8 66),
    (.eval (.call 4 [(.lend (.Owner (6, [])))]) (.store (.Owner (8, [])) 67)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 68)] ++
    [
    (.perform (.inspect (.copyInt (.Owner (7, [])))) 69),
    (.perform (.inspect (.copyInt (.Owner (8, [])))) 70),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementRead.evidence = [
    [
    row 1 [off, off, off, (.record off off), (.record off off)] [],
    row 2 [off, off, off, (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 3 [off, off, off, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 4 [off, off, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 3)])],
    row 5 [off, off, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 6 [off, onBit, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])],
    row 7 [off, onBit, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 8 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 9 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 10 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]] ++
    [
    row 19 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 11 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 20 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 12 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 13 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 14 [off, onBit, onBit, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 15 [off, onBit, onBit, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 16 [off, onBit, onBit, (.record onBit onBit), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 17 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])],
    row 18 [off, onBit, onBit, (.record onBit onBit), (.record off off)] [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 3)])]],
    [
    row 21 [off, off, off, (.record off off), off] [],
    row 22 [off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 23 [off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 24 [off, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3)])],
    row 25 [off, off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 26 [off, off, off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 27 [off, off, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [],
    row 28 [off, off, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [])],
    row 29 [off, off, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [onBit, off, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 31 [onBit, off, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 32 [onBit, off, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 33 [onBit, off, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [onBit, onBit, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 35 [onBit, onBit, (.record off off), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 36 [onBit, onBit, (.record onBit onBit), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 37 [onBit, onBit, (.record onBit onBit), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 38 [onBit, onBit, (.record onBit onBit), off, off, off, off, off, off, (.record onBit onBit), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 39 [onBit, onBit, (.record onBit onBit), off, off, off, off, off, off, (.record onBit onBit), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, onBit, (.record onBit onBit), off, off, off, off, off, off, (.record onBit onBit), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, onBit, (.record onBit onBit), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, onBit, (.record onBit onBit), off, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, onBit, (.record onBit onBit), onBit, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 44 [onBit, onBit, (.record onBit onBit), onBit, off, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 47 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, off, off, off, (.record off off), (.record onBit (.record onBit (.record (.unit true) onBit))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, off, off, off, (.record off off), (.record onBit (.record onBit (.record (.unit true) onBit))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, off, off, off, (.record off off), (.record onBit (.record onBit (.record (.unit true) onBit))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, off, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 54 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 55 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 56 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 57 [onBit, onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 58 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 59 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 60 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 61 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 62 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 63 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 64 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, off, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 65 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, onBit, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 66 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, onBit, off, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 67 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, onBit, onBit, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 68 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, onBit, onBit, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 69 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, onBit, onBit, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 70 [onBit, onBit, (.record onBit onBit), onBit, onBit, off, onBit, onBit, onBit, (.record off off), (.record off (.record off (.record hole off))), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 13), (.retireLocal 12), (.retireLocal 7), (.retireLocal 11), (.retireLocal 6), (.retireLocal 10), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 71 [] []],
    [
    row 72 [off] []],
    [
    row 73 [off, onBit] []],
    [
    row 74 [off, (.record onBit onBit)] []],
    [
    row 75 [off] []],
    [
    row 76 [off, (.record onBit (.record onBit (.record (.unit true) onBit)))] []]] := by rfl

theorem request_eq : request OgElementRead.ifc OgElementRead.own OgElementRead.ph OgElementRead.main_rows
    OgElementRead.start OgElementRead.result OgElementRead.after := rfl

theorem verdict_type : validate11 OgElementRead.g OgElementRead.ifc OgElementRead.own OgElementRead.ph
    OgElementRead.evidence 0 OgElementRead.start OgElementRead.main_rows OgElementRead.result OgElementRead.after = true :=
  OgElementRead.verdict

end Core0.OgElementRead.Contracts

namespace Core0.OgElementReadBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementReadBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, (.record intT intT), intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT, (.record intT (.record intT (.record unitT intT))), intT, intT]), 12),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, intT, intT]), 33),
    ((OgSpec.descriptor [] (.owned intT) []), 45),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 46),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 47),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 48),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 49),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 50),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT (.record intT (.record unitT intT))))] (.owned unitT) []), 51)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 4)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1 : Int)) (.int (2 : Int))))]) (.ignore 5)),
    (.declare 2 6),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 7)),
    (.declare 3 8),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 9)),
    (.declare 4 10),
    (.eval (.call 8 [(.lend (.Owner (3, [.Fst]))), (.takeExpr (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (2, [])))]))]))]) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 13),
    (.declare 1 14),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 15)),
    (.declare 4 16),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int))))))) (.store (.Owner (4, [])) 17))] ++
    [
    (.eval (.call 3 []) (.store (.Owner (4, [.Fst])) 18)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [.Snd, .Snd, .Snd])) 19)),
    (.eval (.call 9 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 20)),
    (.declare 2 21),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [])) 22)),
    (.declare 3 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 24)),
    (.declare 5 25),
    (.declare 6 26),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (6, [])) 27)),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.test 28 31)),
    (.openRegion .block 29),
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.store (.Owner (6, [])) 30)),
    (.fallTo 31),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (5, [])) 32)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 34)] ++
    [
    (.declare 0 35),
    (.declare 2 36),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 37)),
    (.eval (.call 0 [(.lend (.Owner (2, [])))]) (.store (.Owner (0, [])) 38)),
    (.declare 1 39),
    (.declare 3 40),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 41)),
    (.eval (.call 1 [(.lend (.Owner (3, [])))]) (.store (.Owner (1, [])) 42)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 43),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 44),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementReadBad.evidence = [
    [
    row 1 [off, off, off, (.record off off), off] [],
    row 2 [off, off, off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [off, off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 7 [off, off, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 8 [off, off, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 12 [off, off, off, off, (.record off (.record off (.record hole off))), off, off] [],
    row 13 [off, off, off, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [])],
    row 14 [off, off, off, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 15 [off, onBit, off, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 16 [off, onBit, off, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 17 [off, onBit, off, off, (.record onBit (.record onBit (.record (.unit true) onBit))), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 18 [off, onBit, off, off, (.record onBit (.record onBit (.record (.unit true) onBit))), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 19 [off, onBit, off, off, (.record onBit (.record onBit (.record (.unit true) onBit))), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 20 [off, onBit, off, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1)])],
    row 21 [off, onBit, off, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1)])]] ++
    [
    row 22 [off, off, onBit, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1)])],
    row 23 [off, off, onBit, off, (.record off (.record off (.record hole off))), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1)])]],
    [
    row 33 [off, off, off, off] [],
    row 34 [off, off, off, off] [((.lOpen .block), [])],
    row 35 [off, off, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 36 [off, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 37 [off, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 38 [onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 39 [onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 40 [onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 41 [onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 42 [onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]] ++
    [
    row 43 [onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])],
    row 44 [onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2), (.retireLocal 0)])]],
    [
    row 45 [] []],
    [
    row 46 [off, (.record onBit onBit)] []],
    [
    row 47 [off] []],
    [
    row 48 [off] []],
    [
    row 49 [onBit] []],
    [
    row 50 [off, onBit] []],
    [
    row 51 [off, (.record onBit (.record onBit (.record (.unit true) onBit)))] []]] := by rfl

theorem request_eq : request OgElementReadBad.ifc OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.main_rows
    OgElementReadBad.start OgElementReadBad.result OgElementReadBad.after := rfl

theorem verdict_type : validate11 OgElementReadBad.g OgElementReadBad.ifc OgElementReadBad.own OgElementReadBad.ph
    OgElementReadBad.evidence 0 OgElementReadBad.start OgElementReadBad.main_rows OgElementReadBad.result OgElementReadBad.after = false :=
  OgElementReadBad.verdict

end Core0.OgElementReadBad.Contracts

namespace Core0.OgElementStore.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgElementStore.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byBorrow, intT), (.byBorrow, intT), (.byTake, (.record intT intT))] (.owned unitT) [(.record intT intT)]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT intT), (.record intT intT), (.record intT intT), intT, intT]), 7),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 31),
    ((OgSpec.descriptor [] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 33),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 34)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.move (3, []))) (.store (.Owner (4, [])) 4)),
    (.perform (.inspect (.copyInt (.Via 0 [.Fst]))) 5),
    (.eval (.call 2 [(.takeMove (4, []))]) (.store (.Via 0 [.Fst]) 6)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 8),
    (.declare 0 9),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 10)),
    (.declare 4 11),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (4, [])) 12)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (4, [.Fst])) 13)),
    (.eval (.call 3 []) (.store (.Owner (4, [.Snd])) 14)),
    (.eval (.call 4 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 15)),
    (.declare 1 16),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 17))] ++
    [
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeMove (0, []))]) (.ignore 18)),
    (.declare 2 19),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Fst])) 20)),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [.Snd])) 21)),
    (.declare 3 22),
    (.eval (.atom (.lit (.int (7 : Int)))) (.store (.Owner (3, [.Fst])) 23)),
    (.eval (.call 3 []) (.store (.Owner (3, [.Snd])) 24)),
    (.declare 5 25),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 26)),
    (.declare 6 27),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 28)),
    (.eval (.call 0 [(.lend (.Owner (2, []))), (.lend (.Owner (5, []))), (.lend (.Owner (6, []))), (.takeMove (3, []))]) (.ignore 29)),
    (.perform (.inspect (.copyInt (.Owner (2, [.Fst])))) 30),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgElementStore.evidence = [
    [
    row 1 [(.record off off), off, off, (.record onBit onBit), (.record off off)] [],
    row 2 [(.record off off), off, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off, (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [(.record off off), off, off, (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [(.record off off), off, off, (.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 4)])],
    row 6 [(.record off off), off, off, (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4)])]],
    [
    row 7 [off, off, (.record off off), (.record off off), (.record off off), off, off] [],
    row 8 [off, off, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [])],
    row 9 [off, off, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 10 [onBit, off, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 11 [onBit, off, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 12 [onBit, off, (.record off off), (.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 13 [onBit, off, (.record off off), (.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 14 [onBit, off, (.record off off), (.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 15 [onBit, off, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0)])],
    row 16 [onBit, off, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]] ++
    [
    row 17 [onBit, onBit, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 18 [off, onBit, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 19 [off, onBit, (.record off off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 20 [off, off, (.record onBit off), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 21 [off, off, (.record onBit onBit), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 22 [off, off, (.record onBit onBit), (.record off off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 23 [off, off, (.record onBit onBit), (.record onBit off), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 24 [off, off, (.record onBit onBit), (.record onBit onBit), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 25 [off, off, (.record onBit onBit), (.record onBit onBit), (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 26 [off, off, (.record onBit onBit), (.record onBit onBit), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]] ++
    [
    row 27 [off, off, (.record onBit onBit), (.record onBit onBit), (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 28 [off, off, (.record onBit onBit), (.record onBit onBit), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 29 [off, off, (.record onBit onBit), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])],
    row 30 [off, off, (.record onBit onBit), (.record off off), (.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 4), (.retireLocal 0)])]],
    [
    row 31 [(.record onBit onBit)] []],
    [
    row 32 [] []],
    [
    row 33 [off, (.record onBit onBit)] []],
    [
    row 34 [off, onBit] []]] := by rfl

theorem request_eq : request OgElementStore.ifc OgElementStore.own OgElementStore.ph OgElementStore.main_rows
    OgElementStore.start OgElementStore.result OgElementStore.after := rfl

theorem verdict_type : validate11 OgElementStore.g OgElementStore.ifc OgElementStore.own OgElementStore.ph
    OgElementStore.evidence 0 OgElementStore.start OgElementStore.main_rows OgElementStore.result OgElementStore.after = true :=
  OgElementStore.verdict

end Core0.OgElementStore.Contracts
