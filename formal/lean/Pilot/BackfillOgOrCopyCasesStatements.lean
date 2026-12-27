import Pilot.BackfillOgOrCopyCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgOrCopy.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOrCopy.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT (.record (.record intT (.record intT intT)) (.record (.record intT (.record intT intT)) intT))))))] (.owned intT) [intT, intT, (.record intT intT), intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT (.record (.record intT (.record intT intT)) (.record (.record intT (.record intT intT)) intT))))))] (.owned intT) [intT, intT]), 24),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record intT (.record intT (.record (.record intT (.record intT intT)) (.record (.record intT (.record intT intT)) intT))))), (.record intT (.record intT (.record intT (.record (.record intT (.record intT intT)) (.record (.record intT (.record intT intT)) intT))))), (.record intT (.record intT (.record intT (.record (.record intT (.record intT intT)) (.record (.record intT (.record intT intT)) intT))))), (.record intT (.record intT (.record intT (.record (.record intT (.record intT intT)) (.record (.record intT (.record intT intT)) intT))))), intT]), 34),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT (.record (.record intT (.record intT intT)) (.record (.record intT (.record intT intT)) intT))))))] (.owned intT) []), 54),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) []), 55),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 56),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 57),
    ((OgSpec.descriptor [] (.owned intT) []), 58),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 59),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 60)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 10)),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 7)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 9)),
    (.fallTo 23),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 11 20)),
    (.openRegion .block 12),
    (.declare 2 13),
    (.declare 3 14),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (2, [])) 15)),
    (.eval (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Snd]))]) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (2, [])) 17))] ++
    [
    (.eval (.call 4 [(.lend (.Via 0 [.Snd, .Snd, .Snd, .Snd, .Fst, .Snd]))]) (.store (.Owner (3, [])) 18)),
    (.eval (.call 5 [(.lend (.Owner (2, []))), (.lend (.Owner (3, [.Snd])))]) (.store (.Owner (4, [])) 19)),
    (.fallTo 23),
    (.openRegion .block 21),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 22)),
    (.fallTo 23),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 25),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 26 33)),
    (.openRegion .block 27),
    (.declare 1 28),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Fst]))) (.store (.Owner (1, [])) 30)),
    (.declare 2 31),
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (2, [])) 32)),
    (.eval (.atom (.move (2, []))) .give),
    (.eval (.atom (.lit (.int (-1 : Int)))) .give)] ++
    [
    (.openRegion .block 35),
    (.declare 0 36),
    (.eval (.call 7 []) (.store (.Owner (0, [])) 37)),
    (.eval (.call 8 [(.lend (.Owner (0, [])))]) (.ignore 38)),
    (.declare 1 39),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (3 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (0 : Int))))))))) (.store (.Owner (1, [])) 40)),
    (.declare 2 41),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (4 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (0 : Int))))))))) (.store (.Owner (2, [])) 42)),
    (.declare 3 43),
    (.eval (.atom (.lit (.record (.int (3 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.record (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.int (5 : Int)))) (.int (0 : Int))))))))) (.store (.Owner (3, [])) 44)),
    (.declare 4 45),
    (.eval (.atom (.lit (.record (.int (4 : Int)) (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.record (.record (.int (0 : Int)) (.record (.int (0 : Int)) (.int (0 : Int)))) (.int (0 : Int))))))))) (.store (.Owner (4, [])) 46)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (4, [.Snd, .Snd, .Snd, .Snd, .Snd])) 47)),
    (.declare 5 48),
    (.eval (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (1, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (1, [])))]))]) (.store (.Owner (5, [])) 49)),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.takeExpr (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (2, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (2, [])))]))]))]) (.store (.Owner (5, [])) 50)),
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.takeExpr (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (3, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (3, [])))]))]))]) (.store (.Owner (5, [])) 51))] ++
    [
    (.eval (.call 6 [(.lend (.Owner (5, []))), (.takeExpr (.call 9 [(.takeExpr (.call 0 [(.lend (.Owner (4, [])))])), (.takeExpr (.call 1 [(.lend (.Owner (4, [])))]))]))]) (.store (.Owner (5, [])) 52)),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 53),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOrCopy.evidence = [
    [
    row 1 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [],
    row 2 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 4 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 10 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 5 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 11 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 20 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 4)])],
    row 6 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 12 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 21 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 7 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 13 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 22 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4)])],
    row 8 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), onBit, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 14 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 23 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 4)])],
    row 9 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), onBit, off, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 15 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, onBit, (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 16 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]] ++
    [
    row 17 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 18 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])],
    row 19 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 4)])]],
    [
    row 24 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off] [],
    row 25 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off] [((.lOpen .block), [])],
    row 26 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off] [((.lOpen .block), [])],
    row 33 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off] [((.lOpen .block), [])],
    row 27 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off] [((.lOpen .block), []), ((.lOpen .block), [])],
    row 28 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 29 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 30 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])],
    row 31 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])],
    row 32 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]],
    [
    row 34 [off, (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [],
    row 35 [off, (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [])],
    row 36 [off, (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 37 [onBit, (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 38 [onBit, (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 39 [onBit, (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 40 [onBit, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 41 [onBit, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 42 [onBit, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 43 [onBit, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 44 [onBit, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 45 [onBit, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off))))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 46 [onBit, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 47 [off, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 48 [off, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 49 [off, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 50 [off, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 51 [off, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 52 [off, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 53 [off, (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), (.record onBit (.record onBit (.record onBit (.record (.record onBit (.record onBit onBit)) (.record (.record onBit (.record onBit onBit)) onBit))))), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 54 [(.record off (.record off (.record off (.record (.record off (.record off off)) (.record (.record off (.record off off)) off)))))] []],
    [
    row 55 [(.record off off)] []],
    [
    row 56 [off, off] []],
    [
    row 57 [off, onBit] []],
    [
    row 58 [] []],
    [
    row 59 [off] []],
    [
    row 60 [onBit, onBit] []]] := by rfl

theorem request_eq : request OgOrCopy.ifc OgOrCopy.own OgOrCopy.ph OgOrCopy.main_rows
    OgOrCopy.start OgOrCopy.result OgOrCopy.after := rfl

theorem verdict_type : validate11 OgOrCopy.g OgOrCopy.ifc OgOrCopy.own OgOrCopy.ph
    OgOrCopy.evidence 0 OgOrCopy.start OgOrCopy.main_rows OgOrCopy.result OgOrCopy.after = true :=
  OgOrCopy.verdict

end Core0.OgOrCopy.Contracts

namespace Core0.OgOrCopyBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOrCopyBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record intT (.record intT unitT))), unitT, intT, intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT (.record intT unitT))))] (.owned intT) []), 26)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.int (0 : Int)) (.record (.int (4 : Int)) (.unit ())))))) (.store (.Owner (0, [])) 4)),
    (.perform (.watchMut 4 (0, []) []) 5),
    (.declare 3 6),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.test 7 13)),
    (.openRegion .block 8),
    (.declare 2 9),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Fst])))) (.store (.Owner (2, [])) 10)),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst])))) (.store (.Owner (2, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 12)),
    (.fallTo 16),
    (.openRegion .block 14),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 15)),
    (.fallTo 16),
    (.perform (.lastMut 4) 17)] ++
    [
    (.openRegion .block 18),
    (.openRegion .block 19),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.int (7 : Int)) (.record (.int (0 : Int)) (.unit ())))))) (.store (.Owner (0, [])) 20)),
    (.fallTo 21),
    (.fallTo 22),
    (.perform (.watchMut 4 (0, []) []) 23),
    (.perform (.lastMut 4) 24),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOrCopyBad.evidence = [
    [
    row 1 [(.record off (.record off (.record off hole))), hole, off, off] [],
    row 2 [(.record off (.record off (.record off hole))), hole, off, off] [((.lOpen .block), [])],
    row 3 [(.record off (.record off (.record off hole))), hole, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 4 [(.record onBit (.record onBit (.record onBit (.unit true)))), hole, off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 5 [(.record onBit (.record onBit (.record onBit (.unit true)))), hole, off, off] [((.lOpen .block), [(.retireLocal 0)])] (([], []), [(.mk 4 (0, []) [])]),
    row 6 [(.record onBit (.record onBit (.record onBit (.unit true)))), hole, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0)])] (([], []), [(.mk 4 (0, []) [])])],
    [
    row 26 [(.record off (.record off (.record off hole)))] []]] := by rfl

theorem request_eq : request OgOrCopyBad.ifc OgOrCopyBad.own OgOrCopyBad.ph OgOrCopyBad.main_rows
    OgOrCopyBad.start OgOrCopyBad.result OgOrCopyBad.after := rfl

theorem verdict_type : validate11 OgOrCopyBad.g OgOrCopyBad.ifc OgOrCopyBad.own OgOrCopyBad.ph
    OgOrCopyBad.evidence 0 OgOrCopyBad.start OgOrCopyBad.main_rows OgOrCopyBad.result OgOrCopyBad.after = false :=
  OgOrCopyBad.verdict

end Core0.OgOrCopyBad.Contracts

namespace Core0.OgOrPattern.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOrPattern.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) [intT]), 11),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT (.record intT intT))), (.record intT (.record unitT (.record intT intT)))]), 25),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [] (.owned intT) []), 37)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 4 7)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [])) 6)),
    (.fallTo 10),
    (.openRegion .block 8),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 9)),
    (.fallTo 10),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 1 13),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 14)),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 15 18)),
    (.openRegion .block 16),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 17))] ++
    [
    (.fallTo 20),
    (.openRegion .block 19),
    (.fallTo 20),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.test 21 24)),
    (.openRegion .block 22),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (10 : Int)))]) (.store (.Owner (1, [])) 23)),
    (.fallTo 24),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 26),
    (.declare 0 27),
    (.eval (.atom (.lit (.record (.int (2 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (0, [])) 28)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 29)),
    (.declare 1 30),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (3 : Int)) (.int (0 : Int))))))) (.store (.Owner (1, [])) 31)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 32)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 33)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.ignore 34))] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOrPattern.evidence = [
    [
    row 1 [(.record off (.record hole (.record off off))), off] [],
    row 2 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 7 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 8 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 6 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 9 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 10 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 11 [(.record off (.record hole (.record off off))), off] [],
    row 12 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), [])],
    row 13 [(.record off (.record hole (.record off off))), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 14 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 15 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 18 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 16 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 19 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 17 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 20 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 21 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 24 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), [(.retireLocal 1)])],
    row 22 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 23 [(.record off (.record hole (.record off off))), onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 25 [(.record off (.record hole (.record off off))), (.record off (.record hole (.record off off)))] [],
    row 26 [(.record off (.record hole (.record off off))), (.record off (.record hole (.record off off)))] [((.lOpen .block), [])],
    row 27 [(.record off (.record hole (.record off off))), (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 28 [(.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 29 [(.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 0)])],
    row 30 [(.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 31 [(.record onBit (.record (.unit true) (.record onBit onBit))), (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 32 [(.record onBit (.record (.unit true) (.record onBit onBit))), (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record onBit (.record (.unit true) (.record onBit onBit))), (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 34 [(.record onBit (.record (.unit true) (.record onBit onBit))), (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]],
    [
    row 35 [(.record off (.record hole (.record off off)))] []],
    [
    row 36 [off, onBit] []],
    [
    row 37 [] []]] := by rfl

theorem request_eq : request OgOrPattern.ifc OgOrPattern.own OgOrPattern.ph OgOrPattern.main_rows
    OgOrPattern.start OgOrPattern.result OgOrPattern.after := rfl

theorem verdict_type : validate11 OgOrPattern.g OgOrPattern.ifc OgOrPattern.own OgOrPattern.ph
    OgOrPattern.evidence 0 OgOrPattern.start OgOrPattern.main_rows OgOrPattern.result OgOrPattern.after = true :=
  OgOrPattern.verdict

end Core0.OgOrPattern.Contracts

namespace Core0.OgOrPatternBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOrPatternBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT (.record unitT intT)))] (.owned unitT) []), 1),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT (.record unitT intT)), unitT, unitT, intT]), 4),
    ((OgSpec.descriptor [] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 31)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 3 6),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 7)),
    (.declare 0 8),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (0, [])) 9)),
    (.eval (.call 2 []) (.store (.Owner (0, [.Snd, .Snd])) 10)),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 11 17)),
    (.openRegion .block 12),
    (.perform (.watch 3 (0, [.Snd, .Snd]) []) 13),
    (.perform (.watch 2 (0, [.Snd, .Snd]) []) 14),
    (.perform (.last 3) 15),
    (.perform (.last 3) 16),
    (.fallTo 20)] ++
    [
    (.openRegion .block 18),
    (.perform (.watch 2 (3, []) []) 19),
    (.fallTo 20),
    (.perform (.last 3) 21),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 22)),
    (.openRegion .block 23),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 24)),
    (.fallTo 25),
    (.perform (.touch 2) 26),
    (.perform (.last 2) 27),
    (.perform (.last 3) 28),
    (.perform (.last 2) 29),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOrPatternBad.evidence = [
    [
    row 1 [(.record off (.record hole off))] [],
    row 2 [(.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [(.record off (.record hole off))] [((.lOpen .block), [])]],
    [
    row 4 [(.record off (.record hole off)), hole, hole, off] [],
    row 5 [(.record off (.record hole off)), hole, hole, off] [((.lOpen .block), [])],
    row 6 [(.record off (.record hole off)), hole, hole, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 7 [(.record off (.record hole off)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [(.record off (.record hole off)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 9 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 10 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 11 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 17 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 12 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]] ++
    [
    row 18 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 13 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [])]), []),
    row 19 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 14 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, []), (3, [])]), []),
    row 20 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 15 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []),
    row 21 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 16 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []),
    row 22 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 20 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), [])] ++
    [
    row 23 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 21 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []),
    row 24 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 22 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []),
    row 25 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 23 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), []),
    row 26 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])] (([(2, (.loan (.loc (3, []))))], [(2, [])]), []),
    row 27 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 28 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])],
    row 29 [(.record onBit (.record (.unit true) onBit)), hole, hole, onBit] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]],
    [
    row 30 [] []],
    [
    row 31 [(.record off (.record hole off))] []]] := by rfl

theorem request_eq : request OgOrPatternBad.ifc OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.main_rows
    OgOrPatternBad.start OgOrPatternBad.result OgOrPatternBad.after := rfl

theorem verdict_type : validate11 OgOrPatternBad.g OgOrPatternBad.ifc OgOrPatternBad.own OgOrPatternBad.ph
    OgOrPatternBad.evidence 0 OgOrPatternBad.start OgOrPatternBad.main_rows OgOrPatternBad.result OgOrPatternBad.after = false :=
  OgOrPatternBad.verdict

end Core0.OgOrPatternBad.Contracts

namespace Core0.OgOwnIndex.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOwnIndex.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT]), 1),
    ((OgSpec.descriptor [(.byMut, (.record intT intT))] (.owned unitT) []), 7),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) [intT, intT]), 10),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT)]), 16),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 26),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 27),
    ((OgSpec.descriptor [] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 29)]
    ([
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 4)),
    (.declare 2 5),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 6)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 8),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 [.Fst]) 9)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 11),
    (.declare 1 12),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 13)),
    (.declare 2 14),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 15)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 17)] ++
    [
    (.declare 0 18),
    (.eval (.call 6 []) (.store (.Owner (0, [.Fst])) 19)),
    (.eval (.call 6 []) (.store (.Owner (0, [.Snd])) 20)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.int (4 : Int)))]) (.ignore 21)),
    (.eval (.call 7 [(.lend (.Owner (0, [.Snd]))), (.takeExpr (.call 6 []))]) (.ignore 22)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 23)),
    (.eval (.call 0 [(.lend (.Owner (0, [.Fst])))]) (.ignore 24)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 25)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOwnIndex.evidence = [
    [
    row 1 [off, off, off] [],
    row 2 [off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 6 [off, onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 7 [(.record off off)] [],
    row 8 [(.record off off)] [((.lOpen .block), [])],
    row 9 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 10 [(.record off off), off, off] [],
    row 11 [(.record off off), off, off] [((.lOpen .block), [])],
    row 12 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 13 [(.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 14 [(.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 15 [(.record off off), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 16 [(.record off off)] [],
    row 17 [(.record off off)] [((.lOpen .block), [])],
    row 18 [(.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 19 [(.record onBit off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 20 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 21 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 22 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 23 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 24 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])],
    row 25 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 26 [off, onBit] []],
    [
    row 27 [off] []],
    [
    row 28 [] []],
    [
    row 29 [off, onBit] []]] := by rfl

theorem request_eq : request OgOwnIndex.ifc OgOwnIndex.own OgOwnIndex.ph OgOwnIndex.main_rows
    OgOwnIndex.start OgOwnIndex.result OgOwnIndex.after := rfl

theorem verdict_type : validate11 OgOwnIndex.g OgOwnIndex.ifc OgOwnIndex.own OgOwnIndex.ph
    OgOwnIndex.evidence 0 OgOwnIndex.start OgOwnIndex.main_rows OgOwnIndex.result OgOwnIndex.after = true :=
  OgOwnIndex.verdict

end Core0.OgOwnIndex.Contracts

namespace Core0.OgOwnIndexBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOwnIndexBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 16),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 17)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.perform (.watch 1 (0, []) []) 8),
    (.declare 3 9),
    (.eval (.call 1 []) (.store (.Owner (3, [])) 10)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 11),
    (.eval (.atom (.move (3, []))) (.store (.Owner (0, [])) 12)),
    (.perform (.touch 1) 13),
    (.perform (.last 1) 14),
    (.perform (.last 1) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOwnIndexBad.evidence = [
    [
    row 1 [off, hole, off, off] [],
    row 2 [off, hole, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 5 [off, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 6 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 7 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])],
    row 8 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 9 [onBit, hole, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 10 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])] ++
    [
    row 11 [onBit, hole, onBit, onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 2)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])],
    [
    row 16 [] []],
    [
    row 17 [off, onBit] []]] := by rfl

theorem request_eq : request OgOwnIndexBad.ifc OgOwnIndexBad.own OgOwnIndexBad.ph OgOwnIndexBad.main_rows
    OgOwnIndexBad.start OgOwnIndexBad.result OgOwnIndexBad.after := rfl

theorem verdict_type : validate11 OgOwnIndexBad.g OgOwnIndexBad.ifc OgOwnIndexBad.own OgOwnIndexBad.ph
    OgOwnIndexBad.evidence 0 OgOwnIndexBad.start OgOwnIndexBad.main_rows OgOwnIndexBad.result OgOwnIndexBad.after = false :=
  OgOwnIndexBad.verdict

end Core0.OgOwnIndexBad.Contracts

namespace Core0.OgOwnedFirst.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOwnedFirst.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned (.record intT intT)) [(.record intT intT)]), 1),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT intT)) [(.record intT intT), intT]), 6),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byTake, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT]), 12),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) []), 16),
    ((OgSpec.descriptor [(.byTake, intT), (.byBorrow, intT)] (.owned intT) [intT]), 19),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT intT), intT, intT, intT, intT, (.record intT intT), (.record intT intT), (.record intT intT), intT, (.record intT intT), intT, intT]), 23),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 67),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned (.record intT intT)) []), 68),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 69),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 70),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 71),
    ((OgSpec.descriptor [] (.owned intT) []), 72),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 73),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT intT)) []), 74)]
    ([
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.lend (.Via 0 [.Fst]))]) (.store (.Owner (1, [.Fst])) 4)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd]))) (.store (.Owner (1, [.Snd])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.declare 2 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 10)),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 11)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 13),
    (.declare 3 14),
    (.eval (.call 10 [(.takeExpr (.call 8 [(.lend (.Owner (1, [.Snd]))), (.lend (.Via 0 [.Snd]))])), (.takeExpr (.call 9 [(.takeExpr (.call 6 [(.lend (.Via 2 []))]))]))]) (.store (.Owner (3, [])) 15)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 17)] ++
    [
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Via 0 []) 18)),
    (.eval (.atom (.lit (.int (1 : Int)))) .give),
    (.openRegion .block 20),
    (.declare 2 21),
    (.eval (.call 8 [(.lend (.Owner (0, []))), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 22)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 24),
    (.declare 0 25),
    (.eval (.call 11 []) (.store (.Owner (0, [])) 26)),
    (.declare 6 27),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (6, [])) 28)),
    (.eval (.call 11 []) (.store (.Owner (6, [.Fst])) 29)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (6, [.Snd])) 30)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 31)),
    (.declare 7 32),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (7, [])) 33)),
    (.eval (.call 11 []) (.store (.Owner (7, [.Fst])) 34))] ++
    [
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (7, [.Snd])) 35)),
    (.eval (.call 12 [(.lend (.Owner (0, []))), (.takeMove (7, []))]) (.ignore 36)),
    (.declare 1 37),
    (.eval (.call 11 []) (.store (.Owner (1, [.Fst])) 38)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (1, [.Snd])) 39)),
    (.declare 2 40),
    (.declare 9 41),
    (.declare 8 42),
    (.borrow .Shared (.Owner (1, [])) 43),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (8, [])) 44)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeMove (8, [])), (.lend (.Owner (0, [])))]) (.store (.Owner (9, [])) 45)),
    (.endChild 46),
    (.fallTo 47),
    (.eval (.atom (.move (9, []))) (.store (.Owner (2, [])) 48)),
    (.declare 3 49),
    (.declare 11 50),
    (.declare 10 51)] ++
    [
    (.borrow .Shared (.Owner (1, [])) 52),
    (.eval (.call 13 [(.lend (.Owner (0, [])))]) (.store (.Owner (10, [])) 53)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeMove (10, [])), (.lend (.Owner (0, [])))]) (.store (.Owner (11, [])) 54)),
    (.endChild 55),
    (.fallTo 56),
    (.eval (.atom (.move (11, []))) (.store (.Owner (3, [])) 57)),
    (.declare 4 58),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 59)),
    (.declare 5 60),
    (.declare 12 61),
    (.eval (.call 3 [(.lend (.Owner (4, [])))]) (.store (.Owner (12, [])) 62)),
    (.eval (.call 4 [(.takeMove (12, [])), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 63)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 64),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 65),
    (.perform (.inspect (.copyInt (.Owner (5, [])))) 66),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOwnedFirst.evidence = [
    [
    row 1 [(.record off off), (.record off off)] [],
    row 2 [(.record off off), (.record off off)] [((.lOpen .block), [])],
    row 3 [(.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [(.record off off), (.record onBit off)] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [(.record off off), (.record onBit onBit)] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 6 [off, (.record off off), off] [],
    row 7 [off, (.record off off), off] [((.lOpen .block), [])],
    row 8 [off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 10 [off, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 11 [off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 12 [(.record off off), (.record onBit onBit), off, off] [],
    row 13 [(.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [])],
    row 14 [(.record off off), (.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 15 [(.record off off), (.record onBit onBit), off, onBit] [((.lOpen .block), [(.retireLocal 3)])]],
    [
    row 16 [off] [],
    row 17 [off] [((.lOpen .block), [])],
    row 18 [off] [((.lOpen .block), [])]],
    [
    row 19 [onBit, off, off] [],
    row 20 [onBit, off, off] [((.lOpen .block), [])],
    row 21 [onBit, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 22 [onBit, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 23 [off, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [],
    row 24 [off, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [])],
    row 25 [off, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 26 [onBit, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 27 [onBit, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 28 [onBit, (.record off off), off, off, off, off, (.record onBit onBit), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 29 [onBit, (.record off off), off, off, off, off, (.record onBit onBit), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 30 [onBit, (.record off off), off, off, off, off, (.record onBit onBit), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 31 [onBit, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 0)])],
    row 32 [onBit, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]] ++
    [
    row 33 [onBit, (.record off off), off, off, off, off, (.record off off), (.record onBit onBit), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 34 [onBit, (.record off off), off, off, off, off, (.record off off), (.record onBit onBit), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 35 [onBit, (.record off off), off, off, off, off, (.record off off), (.record onBit onBit), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 36 [onBit, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 37 [onBit, (.record off off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 38 [onBit, (.record onBit off), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 39 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 40 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 41 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 42 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]] ++
    [
    row 43 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 44 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record onBit onBit), off, (.record off off), off, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 45 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), onBit, (.record off off), off, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 46 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), onBit, (.record off off), off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 47 [onBit, (.record onBit onBit), off, off, off, off, (.record off off), (.record off off), (.record off off), onBit, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 48 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 49 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 50 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 51 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 52 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]] ++
    [
    row 53 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record onBit onBit), off, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 54 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), onBit, off] [((.lChild .Shared (.loc (1, [])) (.mk [] (.loc (1, []))) [(.Shared, (.loc (1, [])))]), []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 55 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), onBit, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 56 [onBit, (.record onBit onBit), onBit, off, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), onBit, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 57 [onBit, (.record onBit onBit), onBit, onBit, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 58 [onBit, (.record onBit onBit), onBit, onBit, off, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 59 [onBit, (.record onBit onBit), onBit, onBit, onBit, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 60 [onBit, (.record onBit onBit), onBit, onBit, onBit, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 61 [onBit, (.record onBit onBit), onBit, onBit, onBit, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 62 [onBit, (.record onBit onBit), onBit, onBit, onBit, off, (.record off off), (.record off off), (.record off off), off, (.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]] ++
    [
    row 63 [onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 64 [onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 65 [onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])],
    row 66 [onBit, (.record onBit onBit), onBit, onBit, onBit, onBit, (.record off off), (.record off off), (.record off off), off, (.record off off), off, off] [((.lOpen .block), [(.retireLocal 12), (.retireLocal 5), (.retireLocal 4), (.retireLocal 10), (.retireLocal 11), (.retireLocal 3), (.retireLocal 8), (.retireLocal 9), (.retireLocal 2), (.retireLocal 1), (.retireLocal 7), (.retireLocal 6), (.retireLocal 0)])]],
    [
    row 67 [off] []],
    [
    row 68 [off, off] []],
    [
    row 69 [off, off] []],
    [
    row 70 [onBit] []],
    [
    row 71 [onBit, onBit] []],
    [
    row 72 [] []],
    [
    row 73 [off, (.record onBit onBit)] []],
    [
    row 74 [off] []]] := by rfl

theorem request_eq : request OgOwnedFirst.ifc OgOwnedFirst.own OgOwnedFirst.ph OgOwnedFirst.main_rows
    OgOwnedFirst.start OgOwnedFirst.result OgOwnedFirst.after := rfl

theorem verdict_type : validate11 OgOwnedFirst.g OgOwnedFirst.ifc OgOwnedFirst.own OgOwnedFirst.ph
    OgOwnedFirst.evidence 0 OgOwnedFirst.start OgOwnedFirst.main_rows OgOwnedFirst.result OgOwnedFirst.after = true :=
  OgOwnedFirst.verdict

end Core0.OgOwnedFirst.Contracts

namespace Core0.OgOwnedFirstBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgOwnedFirstBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, intT)] (.owned (.record intT intT)) [(.record intT intT), intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT, intT]), 7),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, (.record intT intT), (.record intT intT), (.record intT intT)]), 13),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned (.record intT intT)) []), 35),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 36),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 37),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 38),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 39),
    ((OgSpec.descriptor [] (.owned intT) []), 40),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, (.record intT intT))] (.owned unitT) []), 41)]
    ([
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.declare 2 4),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 5)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 3 9),
    (.declare 4 10),
    (.eval (.call 6 [(.lend (.Owner (1, [.Snd]))), (.takeExpr (.call 5 [(.takeExpr (.call 4 [(.lend (.Via 0 []))]))]))]) (.store (.Owner (4, [])) 11)),
    (.eval (.call 7 [(.lend (.Owner (4, []))), (.lend (.Via 2 []))]) (.store (.Owner (3, [])) 12)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 14),
    (.declare 0 15),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 16)),
    (.declare 2 17)] ++
    [
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (2, [])) 18)),
    (.eval (.call 8 []) (.store (.Owner (2, [.Fst])) 19)),
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (2, [.Snd])) 20)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (2, []))]) (.ignore 21)),
    (.declare 3 22),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) (.store (.Owner (3, [])) 23)),
    (.eval (.call 8 []) (.store (.Owner (3, [.Fst])) 24)),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (3, [.Snd])) 25)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 26)),
    (.declare 1 27),
    (.eval (.atom (.lit (.int (5 : Int)))) (.store (.Owner (1, [])) 28)),
    (.declare 4 29),
    (.borrow .Shared (.Owner (0, [])) 30),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 31)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.takeMove (4, [])), (.lend (.Owner (1, [])))]) (.ignore 32)),
    (.endChild 33),
    (.fallTo 34)] ++
    [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.int (0 : Int))))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgOwnedFirstBad.evidence = [
    [
    row 1 [off, (.record off off), off] [],
    row 2 [off, (.record off off), off] [((.lOpen .block), [])],
    row 3 [off, (.record off off), off] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 5 [off, (.record off off), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 6 [off, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]],
    [
    row 7 [off, (.record onBit onBit), off, off, off] [],
    row 8 [off, (.record onBit onBit), off, off, off] [((.lOpen .block), [])],
    row 9 [off, (.record onBit onBit), off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 10 [off, (.record onBit onBit), off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 11 [off, (.record onBit onBit), off, off, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])],
    row 12 [off, (.record onBit onBit), off, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3)])]],
    [
    row 13 [off, off, (.record off off), (.record off off), (.record off off)] [],
    row 14 [off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [])],
    row 15 [off, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 17 [onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 18 [onBit, off, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 19 [onBit, off, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 20 [onBit, off, (.record onBit onBit), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 21 [onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])],
    row 22 [onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]] ++
    [
    row 23 [onBit, off, (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 24 [onBit, off, (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 25 [onBit, off, (.record off off), (.record onBit onBit), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 26 [onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 27 [onBit, off, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 28 [onBit, onBit, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 29 [onBit, onBit, (.record off off), (.record off off), (.record off off)] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])],
    row 30 [onBit, onBit, (.record off off), (.record off off), (.record off off)] [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3), (.retireLocal 2), (.retireLocal 0)])]],
    [
    row 35 [off, off] []],
    [
    row 36 [off] []],
    [
    row 37 [onBit] []],
    [
    row 38 [off, onBit] []],
    [
    row 39 [off, off] []],
    [
    row 40 [] []],
    [
    row 41 [off, (.record onBit onBit)] []]] := by rfl

theorem request_eq : request OgOwnedFirstBad.ifc OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.main_rows
    OgOwnedFirstBad.start OgOwnedFirstBad.result OgOwnedFirstBad.after := rfl

theorem verdict_type : validate11 OgOwnedFirstBad.g OgOwnedFirstBad.ifc OgOwnedFirstBad.own OgOwnedFirstBad.ph
    OgOwnedFirstBad.evidence 0 OgOwnedFirstBad.start OgOwnedFirstBad.main_rows OgOwnedFirstBad.result OgOwnedFirstBad.after = false :=
  OgOwnedFirstBad.verdict

end Core0.OgOwnedFirstBad.Contracts
