import Pilot.BackfillOgSample1
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgSample1.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgSample1.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byMut, (.record intT intT)), (.byTake, intT)] (.owned intT) []), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 4),
    ((OgSpec.descriptor [] (.owned intT) []), 6),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record intT intT))), (.byBorrow, (.record intT (.record intT intT)))] (.owned intT) []), 8),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 10),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, intT, intT, (.record intT (.record intT intT)), (.record intT (.record intT intT)), (.record intT intT), intT]), 12)]
    ([
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Via 0 [.Snd]) 3)),
    (.eval (.atom (.lit (.int (3 : Int)))) .give),
    (.openRegion .block 5),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 7),
    (.eval (.atom (.lit (.int (7 : Int)))) .give),
    (.openRegion .block 9),
    (.eval (.atom (.copyInt (.Via 1 [.Snd, .Snd]))) .give),
    (.openRegion .block 11),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) .give),
    (.openRegion .block 13),
    (.declare 0 14),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.int (2 : Int))))) (.store (.Owner (0, [])) 15)),
    (.declare 1 16),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.store (.Owner (1, [])) 17))] ++
    [
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (0, [.Fst])) 18)),
    (.declare 2 19),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.takeLiteral (.int (9 : Int)))]) (.store (.Owner (2, [])) 20)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (0, [.Snd])) 21)),
    (.declare 3 22),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 23)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (0, [.Fst])) 24)),
    (.declare 4 25),
    (.eval (.atom (.lit (.record (.int (4 : Int)) (.record (.int (5 : Int)) (.int (6 : Int)))))) (.store (.Owner (4, [])) 26)),
    (.declare 5 27),
    (.eval (.atom (.lit (.record (.int (7 : Int)) (.record (.int (8 : Int)) (.int (9 : Int)))))) (.store (.Owner (5, [])) 28)),
    (.eval (.call 3 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (0, [.Snd])) 29)),
    (.declare 6 30),
    (.eval (.atom (.move (0, []))) (.store (.Owner (6, [])) 31)),
    (.declare 7 32),
    (.eval (.call 4 [(.takeMove (6, []))]) (.store (.Owner (7, [])) 33)),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgSample1.evidence = [
    [
    row 1 [(.record off off), onBit] [],
    row 2 [(.record off off), onBit] [((.lOpen .block), [])],
    row 3 [(.record off off), onBit] [((.lOpen .block), [])]],
    [
    row 4 [(.record off off)] [],
    row 5 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 6 [] [],
    row 7 [] [((.lOpen .block), [])]],
    [
    row 8 [(.record off (.record off off)), (.record off (.record off off))] [],
    row 9 [(.record off (.record off off)), (.record off (.record off off))] [((.lOpen .block), [])]],
    [
    row 10 [(.record onBit onBit)] [],
    row 11 [(.record onBit onBit)] [((.lOpen .block), [])]],
    [
    row 12 [(.record off off), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [],
    row 13 [(.record off off), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [])],
    row 14 [(.record off off), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 15 [(.record onBit onBit), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 0)])],
    row 16 [(.record onBit onBit), off, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 17 [(.record onBit onBit), onBit, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 18 [(.record onBit onBit), onBit, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 19 [(.record onBit onBit), onBit, off, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 20 [(.record onBit onBit), onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 21 [(.record onBit onBit), onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 22 [(.record onBit onBit), onBit, onBit, off, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 23 [(.record onBit onBit), onBit, onBit, onBit, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 24 [(.record onBit onBit), onBit, onBit, onBit, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 25 [(.record onBit onBit), onBit, onBit, onBit, (.record off (.record off off)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 26 [(.record onBit onBit), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 27 [(.record onBit onBit), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record off (.record off off)), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 28 [(.record onBit onBit), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 29 [(.record onBit onBit), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), (.record off off), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 30 [(.record onBit onBit), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), (.record off off), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 31 [(.record off off), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 32 [(.record off off), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 33 [(.record off off), onBit, onBit, onBit, (.record onBit (.record onBit onBit)), (.record onBit (.record onBit onBit)), (.record off off), onBit] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]]] := by rfl

theorem request_eq : request OgSample1.ifc OgSample1.own OgSample1.ph OgSample1.main_rows
    OgSample1.start OgSample1.result OgSample1.after := rfl

theorem verdict_type : validate11 OgSample1.g OgSample1.ifc OgSample1.own OgSample1.ph
    OgSample1.evidence 0 OgSample1.start OgSample1.main_rows OgSample1.result OgSample1.after = true :=
  OgSample1.verdict

end Core0.OgSample1.Contracts
