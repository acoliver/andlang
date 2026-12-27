import Pilot.BackfillOgHoistBranchCases
import Pilot.BackfillOgVerdictStatements

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgHoistBranch.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHoistBranch.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [(.record intT (.record unitT intT))]), 1),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT (.record intT intT)))) [(.record intT (.record unitT (.record intT intT)))]), 12),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT]), 24),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT))] (.owned intT) []), 28),
    ((OgSpec.descriptor [(.byTake, (.record intT intT))] (.owned intT) []), 30),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [intT, intT, intT, (.record intT (.record unitT intT)), (.record intT (.record unitT intT)), intT, (.record intT (.record unitT intT))]), 32),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [intT, intT, intT, (.record intT (.record unitT intT)), (.record intT (.record unitT intT)), (.record intT (.record unitT intT))]), 54),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [(.record intT intT), intT, (.record intT intT), (.record intT (.record unitT (.record intT intT))), (.record intT (.record unitT intT)), (.record intT intT), (.record intT (.record unitT intT))]), 74),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned (.record intT (.record unitT intT))) [(.record intT intT), intT, (.record intT intT), (.record intT (.record unitT (.record intT intT))), (.record intT (.record unitT intT)), (.record intT (.record unitT intT))]), 96),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT, (.record intT (.record unitT intT)), intT]), 116),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned intT) [intT]), 134),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT]), 139),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) [intT, intT]), 166),
    ((OgSpec.descriptor [] (.owned unitT) [intT, (.record intT (.record unitT intT)), intT, (.record intT (.record unitT intT)), intT, (.record intT (.record unitT intT)), intT, (.record intT (.record unitT intT)), intT, intT]), 178),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 206),
    ((OgSpec.descriptor [] (.owned intT) []), 207),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT intT)))] (.owned intT) []), 208),
    ((OgSpec.descriptor [(.byTake, intT), (.byTake, intT)] (.owned intT) []), 209),
    ((OgSpec.descriptor [(.byBorrow, (.record intT (.record unitT (.record intT intT))))] (.owned intT) []), 210),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 211)]
    ([
    (.eval (.call 13 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 4 8)),
    (.openRegion .block 5),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Snd, .Snd])) 7)),
    (.fallTo 11),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (1, [])) 10)),
    (.fallTo 11),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 13),
    (.declare 1 14),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 15 20)),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (1, [])) 17))] ++
    [
    (.eval (.atom (.copyInt (.Via 0 []))) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 18)),
    (.eval (.call 15 []) (.store (.Owner (1, [.Snd, .Snd, .Snd])) 19)),
    (.fallTo 23),
    (.openRegion .block 21),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.record (.int (0 : Int)) (.int (0 : Int))))))) (.store (.Owner (1, [])) 22)),
    (.fallTo 23),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 25),
    (.declare 1 26),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (1, [])) 27)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 29),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 31),
    (.eval (.atom (.copyInt (.Owner (0, [.Fst])))) .give),
    (.openRegion .block 33),
    (.declare 2 34)] ++
    [
    (.declare 3 35),
    (.declare 4 36),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 37)),
    (.eval (.call 16 [(.lend (.Owner (4, [])))]) (.test 38 43)),
    (.openRegion .block 39),
    (.declare 1 40),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd])))) (.store (.Owner (1, [])) 41)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (3, [])) 42)),
    (.fallTo 47),
    (.openRegion .block 44),
    (.declare 5 45),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (5, [])) 46)),
    (.eval (.atom (.move (5, []))) .give),
    (.declare 6 48),
    (.eval (.atom (.move (3, []))) (.store (.Owner (6, [])) 49)),
    (.eval (.call 2 [(.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 50)),
    (.declare 7 51)] ++
    [
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (7, [])) 52)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (7, [.Snd, .Snd])) 53)),
    (.eval (.atom (.move (7, []))) .give),
    (.openRegion .block 55),
    (.declare 2 56),
    (.declare 3 57),
    (.declare 4 58),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 59)),
    (.eval (.call 16 [(.lend (.Owner (4, [])))]) (.test 60 65)),
    (.openRegion .block 61),
    (.declare 1 62),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd])))) (.store (.Owner (1, [])) 63)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (3, [])) 64)),
    (.fallTo 69),
    (.openRegion .block 66),
    (.declare 5 67),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (5, [])) 68))] ++
    [
    (.eval (.atom (.move (5, []))) .give),
    (.eval (.call 17 [(.takeExpr (.atom (.move (3, [])))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (2, [])) 70)),
    (.declare 6 71),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (6, [])) 72)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [.Snd, .Snd])) 73)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 75),
    (.declare 2 76),
    (.declare 3 77),
    (.declare 4 78),
    (.eval (.call 1 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 79)),
    (.eval (.call 18 [(.lend (.Owner (4, [])))]) (.test 80 85)),
    (.openRegion .block 81),
    (.declare 1 82),
    (.eval (.atom (.move (4, [.Snd, .Snd]))) (.store (.Owner (1, [])) 83)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (3, [])) 84)),
    (.fallTo 89)] ++
    [
    (.openRegion .block 86),
    (.declare 5 87),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (5, [])) 88)),
    (.eval (.atom (.move (5, []))) .give),
    (.declare 6 90),
    (.eval (.atom (.move (3, []))) (.store (.Owner (6, [])) 91)),
    (.eval (.call 3 [(.lend (.Owner (6, [])))]) (.store (.Owner (2, [])) 92)),
    (.declare 7 93),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (7, [])) 94)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (7, [.Snd, .Snd])) 95)),
    (.eval (.atom (.move (7, []))) .give),
    (.openRegion .block 97),
    (.declare 2 98),
    (.declare 3 99),
    (.declare 4 100),
    (.eval (.call 1 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 101)),
    (.eval (.call 18 [(.lend (.Owner (4, [])))]) (.test 102 107))] ++
    [
    (.openRegion .block 103),
    (.declare 1 104),
    (.eval (.atom (.move (4, [.Snd, .Snd]))) (.store (.Owner (1, [])) 105)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (3, [])) 106)),
    (.fallTo 111),
    (.openRegion .block 108),
    (.declare 5 109),
    (.eval (.atom (.lit (.record (.int (0 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (5, [])) 110)),
    (.eval (.atom (.move (5, []))) .give),
    (.eval (.call 4 [(.takeMove (3, []))]) (.store (.Owner (2, [])) 112)),
    (.declare 6 113),
    (.eval (.atom (.lit (.record (.int (1 : Int)) (.record (.unit ()) (.int (0 : Int)))))) (.store (.Owner (6, [])) 114)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (6, [.Snd, .Snd])) 115)),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 117),
    (.declare 2 118),
    (.declare 3 119)] ++
    [
    (.declare 4 120),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 121)),
    (.eval (.call 16 [(.lend (.Owner (4, [])))]) (.test 122 127)),
    (.openRegion .block 123),
    (.declare 1 124),
    (.eval (.atom (.copyInt (.Owner (4, [.Snd, .Snd])))) (.store (.Owner (1, [])) 125)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (3, [])) 126)),
    (.fallTo 130),
    (.openRegion .block 128),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 129)),
    (.fallTo 130),
    (.declare 5 131),
    (.eval (.atom (.move (3, []))) (.store (.Owner (5, [])) 132)),
    (.eval (.call 2 [(.lend (.Owner (5, [])))]) (.store (.Owner (2, [])) 133)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 135),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Via 0 []) 136))] ++
    [
    (.declare 1 137),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.store (.Owner (1, [])) 138)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 140),
    (.declare 1 141),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 142)),
    (.declare 2 143),
    (.declare 3 144),
    (.perform (.inspect (.copyInt (.Via 0 []))) 145),
    (.eval (.call 14 [(.lend (.Via 0 [])), (.takeLiteral (.int (0 : Int)))]) (.test 146 149)),
    (.openRegion .block 147),
    (.eval (.call 10 [(.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 148)),
    (.fallTo 152),
    (.openRegion .block 150),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 151)),
    (.fallTo 152),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.test 153 156))] ++
    [
    (.openRegion .block 154),
    (.eval (.call 14 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0 : Int)))]) (.store (.Owner (3, [])) 155)),
    (.fallTo 156),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (2, [])) 157)),
    (.declare 4 158),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.test 159 162)),
    (.openRegion .block 160),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (4, [])) 161)),
    (.fallTo 165),
    (.openRegion .block 163),
    (.eval (.call 19 [(.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 164)),
    (.fallTo 165),
    (.eval (.atom (.move (4, []))) .give),
    (.openRegion .block 167),
    (.declare 2 168),
    (.eval (.call 16 [(.lend (.Via 0 []))]) (.test 169 174)),
    (.openRegion .block 170)] ++
    [
    (.declare 1 171),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd]))) (.store (.Owner (1, [])) 172)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (2, [])) 173)),
    (.fallTo 177),
    (.openRegion .block 175),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (2, [])) 176)),
    (.fallTo 177),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 179),
    (.declare 0 180),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (0, [])) 181)),
    (.declare 1 182),
    (.eval (.call 5 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 183)),
    (.eval (.call 12 [(.lend (.Owner (1, [])))]) (.ignore 184)),
    (.declare 2 185),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (2, [])) 186)),
    (.declare 3 187)] ++
    [
    (.eval (.call 6 [(.lend (.Owner (2, [])))]) (.store (.Owner (3, [])) 188)),
    (.eval (.call 12 [(.lend (.Owner (3, [])))]) (.ignore 189)),
    (.declare 4 190),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (4, [])) 191)),
    (.declare 5 192),
    (.eval (.call 7 [(.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 193)),
    (.eval (.call 12 [(.lend (.Owner (5, [])))]) (.ignore 194)),
    (.declare 6 195),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (6, [])) 196)),
    (.declare 7 197),
    (.eval (.call 8 [(.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 198)),
    (.eval (.call 12 [(.lend (.Owner (7, [])))]) (.ignore 199)),
    (.declare 8 200),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (8, [])) 201)),
    (.eval (.call 9 [(.lend (.Owner (8, [])))]) (.ignore 202)),
    (.declare 9 203),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (9, [])) 204))] ++
    [
    (.eval (.call 11 [(.lend (.Owner (9, [])))]) (.ignore 205)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHoistBranch.evidence = [
    [
    row 1 [off, (.record off (.record hole off))] [],
    row 2 [off, (.record off (.record hole off))] [((.lOpen .block), [])],
    row 3 [off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 4 [off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 8 [off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)])],
    row 5 [off, (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 9 [off, (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 6 [off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 10 [off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 7 [off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 11 [off, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 12 [off, (.record off (.record hole (.record off off)))] [],
    row 13 [off, (.record off (.record hole (.record off off)))] [((.lOpen .block), [])],
    row 14 [off, (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 15 [off, (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 20 [off, (.record off (.record hole (.record off off)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 16 [off, (.record off (.record hole (.record off off)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 21 [off, (.record off (.record hole (.record off off)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 17 [off, (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 22 [off, (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])],
    row 18 [off, (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]] ++
    [
    row 23 [off, (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), [(.retireLocal 1)])],
    row 19 [off, (.record onBit (.record (.unit true) (.record onBit onBit)))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 24 [off, off] [],
    row 25 [off, off] [((.lOpen .block), [])],
    row 26 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 27 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 28 [(.record off off)] [],
    row 29 [(.record off off)] [((.lOpen .block), [])]],
    [
    row 30 [(.record onBit onBit)] [],
    row 31 [(.record onBit onBit)] [((.lOpen .block), [])]],
    [
    row 32 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), off, (.record off (.record hole off))] [],
    row 33 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [])],
    row 34 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 35 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 36 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 37 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 38 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 43 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 39 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 44 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 40 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 45 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 41 [off, onBit, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 46 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 42 [off, onBit, off, onBit, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 47 [off, off, off, onBit, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 48 [off, off, off, onBit, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), off, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 49 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 50 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 51 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), onBit, (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 52 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 53 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), onBit, (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 54 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [],
    row 55 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [])],
    row 56 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 57 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 58 [off, off, off, off, (.record off (.record hole off)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 59 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 60 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 65 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 61 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 66 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 62 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 67 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 63 [off, onBit, off, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 68 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 64 [off, onBit, off, onBit, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 69 [off, off, off, onBit, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 70 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 71 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 72 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 73 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 74 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [],
    row 75 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [])],
    row 76 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 77 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 78 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 79 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 80 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 85 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 81 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 86 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 82 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 87 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 83 [off, (.record onBit onBit), off, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 88 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record onBit (.record (.unit true) onBit)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 84 [off, (.record off off), off, (.record onBit onBit), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 89 [off, (.record off off), off, (.record onBit onBit), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 90 [off, (.record off off), off, (.record onBit onBit), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off off), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 91 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record onBit onBit), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 92 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record onBit onBit), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 93 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record onBit onBit), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 94 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record onBit onBit), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 95 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record onBit onBit), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 96 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [],
    row 97 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [])],
    row 98 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 2)])],
    row 99 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 100 [off, (.record off off), off, (.record off off), (.record off (.record hole (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 101 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 102 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 107 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 103 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 108 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 104 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 109 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 105 [off, (.record onBit onBit), off, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 110 [off, (.record off off), off, (.record off off), (.record onBit (.record (.unit true) (.record onBit onBit))), (.record onBit (.record (.unit true) onBit)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 106 [off, (.record off off), off, (.record onBit onBit), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 111 [off, (.record off off), off, (.record onBit onBit), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 112 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 113 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record off (.record hole off))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 114 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 115 [off, (.record off off), onBit, (.record off off), (.record onBit (.record (.unit true) (.record off off))), (.record off (.record hole off)), (.record onBit (.record (.unit true) onBit))] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 116 [off, off, off, off, (.record off (.record hole off)), off] [],
    row 117 [off, off, off, off, (.record off (.record hole off)), off] [((.lOpen .block), [])],
    row 118 [off, off, off, off, (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 119 [off, off, off, off, (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])],
    row 120 [off, off, off, off, (.record off (.record hole off)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 121 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 122 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 127 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 123 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 128 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]] ++
    [
    row 124 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 129 [off, off, off, onBit, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 125 [off, onBit, off, off, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 130 [off, off, off, onBit, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 126 [off, onBit, off, onBit, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 131 [off, off, off, onBit, (.record onBit (.record (.unit true) onBit)), off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 132 [off, off, off, off, (.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])],
    row 133 [off, off, onBit, off, (.record onBit (.record (.unit true) onBit)), onBit] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]],
    [
    row 134 [off, off] [],
    row 135 [off, off] [((.lOpen .block), [])],
    row 136 [off, off] [((.lOpen .block), [])],
    row 137 [off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 138 [off, onBit] [((.lOpen .block), [(.retireLocal 1)])]],
    [
    row 139 [off, off, off, off, off] [],
    row 140 [off, off, off, off, off] [((.lOpen .block), [])],
    row 141 [off, off, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 142 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 1)])],
    row 143 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])],
    row 144 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 145 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 146 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 149 [off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 147 [off, onBit, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 150 [off, onBit, off, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 148 [off, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 151 [off, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 152 [off, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 153 [off, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 156 [off, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 154 [off, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 157 [off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 155 [off, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 158 [off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]] ++
    [
    row 159 [off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 162 [off, onBit, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 160 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 163 [off, onBit, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 161 [off, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 164 [off, onBit, onBit, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])],
    row 165 [off, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]],
    [
    row 166 [(.record off (.record hole off)), off, off] [],
    row 167 [(.record off (.record hole off)), off, off] [((.lOpen .block), [])],
    row 168 [(.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 169 [(.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 174 [(.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 170 [(.record off (.record hole off)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 175 [(.record off (.record hole off)), off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 171 [(.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])],
    row 176 [(.record off (.record hole off)), off, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)])],
    row 172 [(.record off (.record hole off)), onBit, off] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]] ++
    [
    row 177 [(.record off (.record hole off)), off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 173 [(.record off (.record hole off)), onBit, onBit] [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 178 [off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [],
    row 179 [off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [])],
    row 180 [off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 181 [onBit, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 182 [onBit, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 183 [onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 184 [onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 185 [onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 186 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 187 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record off (.record hole off)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 188 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 189 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 190 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 191 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 192 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record off (.record hole off)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 193 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 194 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 195 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 196 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 197 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record off (.record hole off)), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 198 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 199 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 200 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 201 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 202 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 203 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 204 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 205 [onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, (.record onBit (.record (.unit true) onBit)), onBit, onBit] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 206 [off, onBit] []],
    [
    row 207 [] []],
    [
    row 208 [(.record off (.record hole off))] []],
    [
    row 209 [onBit, onBit] []],
    [
    row 210 [(.record off (.record hole (.record off off)))] []],
    [
    row 211 [off] []]] := by rfl

theorem request_eq : request OgHoistBranch.ifc OgHoistBranch.own OgHoistBranch.ph OgHoistBranch.main_rows
    OgHoistBranch.start OgHoistBranch.result OgHoistBranch.after := rfl

theorem verdict_type : validate11 OgHoistBranch.g OgHoistBranch.ifc OgHoistBranch.own OgHoistBranch.ph
    OgHoistBranch.evidence 0 OgHoistBranch.start OgHoistBranch.main_rows OgHoistBranch.result OgHoistBranch.after = true :=
  OgHoistBranch.verdict

end Core0.OgHoistBranch.Contracts

namespace Core0.OgHoistBranchBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHoistBranchBad.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [] (.owned unitT) [intT, intT, unitT, intT, intT, intT, intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 32),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 33),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 34),
    ((OgSpec.descriptor [] (.owned intT) []), 35),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 36)]
    ([
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 4 [(.lend (.Via 0 [])), (.takeExpr (.call 3 [(.takeExpr (.call 2 [(.lend (.Via 1 []))]))]))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 4 7),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (4, [])) 8)),
    (.declare 0 9),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 10)),
    (.declare 1 11),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (1, [])) 12)),
    (.perform (.watch 2 (0, []) []) 13),
    (.declare 3 14),
    (.declare 5 15),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 16),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0 : Int)))]) (.test 17 21))] ++
    [
    (.openRegion .block 18),
    (.eval (.call 6 [(.lend (.Owner (0, [])))]) (.ignore 19)),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (5, [])) 20)),
    (.fallTo 24),
    (.openRegion .block 22),
    (.eval (.atom (.lit (.int (2 : Int)))) (.store (.Owner (5, [])) 23)),
    (.fallTo 24),
    (.declare 6 25),
    (.eval (.atom (.move (5, []))) (.store (.Owner (6, [])) 26)),
    (.perform (.touch 2) 27),
    (.eval (.call 0 [(.lend (.Owner (6, []))), (.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 28)),
    (.perform (.last 2) 29),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 30),
    (.perform (.last 2) 31),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHoistBranchBad.evidence = [
    [
    row 1 [off, off, off] [],
    row 2 [off, off, off] [((.lOpen .block), [])],
    row 3 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [off, off, hole, off, off, off, off] [],
    row 6 [off, off, hole, off, off, off, off] [((.lOpen .block), [])],
    row 7 [off, off, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 8 [off, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 4)])],
    row 9 [off, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 10 [onBit, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])],
    row 11 [onBit, off, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 12 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 13 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 14 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 15 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 16 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 17 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 21 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 18 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 22 [onBit, onBit, hole, off, onBit, off, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 23 [onBit, onBit, hole, off, onBit, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 24 [onBit, onBit, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 25 [onBit, onBit, hole, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 26 [onBit, onBit, hole, off, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 27 [onBit, onBit, hole, off, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 28 [onBit, onBit, hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 29 [onBit, onBit, hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 30 [onBit, onBit, hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])],
    row 31 [onBit, onBit, hole, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 3), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]],
    [
    row 32 [off] []],
    [
    row 33 [onBit] []],
    [
    row 34 [off, onBit] []],
    [
    row 35 [] []],
    [
    row 36 [off] []]] := by rfl

theorem request_eq : request OgHoistBranchBad.ifc OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.main_rows
    OgHoistBranchBad.start OgHoistBranchBad.result OgHoistBranchBad.after := rfl

theorem verdict_type : validate11 OgHoistBranchBad.g OgHoistBranchBad.ifc OgHoistBranchBad.own OgHoistBranchBad.ph
    OgHoistBranchBad.evidence 0 OgHoistBranchBad.start OgHoistBranchBad.main_rows OgHoistBranchBad.result OgHoistBranchBad.after = false :=
  OgHoistBranchBad.verdict

end Core0.OgHoistBranchBad.Contracts

namespace Core0.OgHoistLogicBad.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHoistLogicBad.g = OgSpec.expected [
    ((OgSpec.descriptor [] (.owned unitT) [intT, unitT, unitT, intT, intT, intT, intT]), 1),
    ((OgSpec.descriptor [] (.owned intT) []), 34),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) []), 35)]
    ([
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 5 3),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (5, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.perform (.watch 2 (0, []) []) 8),
    (.declare 3 9),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (3, [])) 10)),
    (.declare 4 11),
    (.declare 6 12),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 13),
    (.openRegion .block 14),
    (.perform (.alias 2 1) 15),
    (.perform (.last 1) 16),
    (.perform (.watch 1 (5, []) []) 17)] ++
    [
    (.perform (.last 1) 18),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [])) 19)),
    (.fallTo 20),
    (.perform (.last 1) 21),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.test 22 25)),
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (1 : Int)))) (.store (.Owner (6, [])) 24)),
    (.fallTo 25),
    (.eval (.atom (.copyInt (.Owner (6, [])))) (.store (.Owner (4, [])) 26)),
    (.perform (.last 1) 27),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 28)),
    (.perform (.touch 2) 29),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 30),
    (.perform (.last 2) 31),
    (.perform (.last 1) 32),
    (.perform (.last 2) 33),
    (.eval (.atom (.lit (.unit ()))) .give)] ++
    [
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHoistLogicBad.evidence = [
    [
    row 1 [off, hole, hole, off, off, off, off] [],
    row 2 [off, hole, hole, off, off, off, off] [((.lOpen .block), [])],
    row 3 [off, hole, hole, off, off, off, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 4 [off, hole, hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 5)])],
    row 5 [off, hole, hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 5)])],
    row 6 [onBit, hole, hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 5)])],
    row 7 [onBit, hole, hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, []))))], [(1, [])]), []),
    row 8 [onBit, hole, hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 9 [onBit, hole, hole, off, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 10 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), [])] ++
    [
    row 11 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 12 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 13 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 14 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 15 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), []),
    row 16 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 17 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(1, (.loan (.loc (5, [])))), (2, (.loan (.loc (0, []))))], [(1, []), (2, [])]), []),
    row 18 [onBit, hole, hole, onBit, off, onBit, off] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 19 [onBit, hole, hole, onBit, off, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 20 [onBit, hole, hole, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])] ++
    [
    row 21 [onBit, hole, hole, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 22 [onBit, hole, hole, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 25 [onBit, hole, hole, onBit, off, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 23 [onBit, hole, hole, onBit, off, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 26 [onBit, hole, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 24 [onBit, hole, hole, onBit, off, onBit, onBit] [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), []),
    row 27 [onBit, hole, hole, onBit, onBit, onBit, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 0), (.retireLocal 5)])] (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])],
    [
    row 34 [] []],
    [
    row 35 [off] []]] := by rfl

theorem request_eq : request OgHoistLogicBad.ifc OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.main_rows
    OgHoistLogicBad.start OgHoistLogicBad.result OgHoistLogicBad.after := rfl

theorem verdict_type : validate11 OgHoistLogicBad.g OgHoistLogicBad.ifc OgHoistLogicBad.own OgHoistLogicBad.ph
    OgHoistLogicBad.evidence 0 OgHoistLogicBad.start OgHoistLogicBad.main_rows OgHoistLogicBad.result OgHoistLogicBad.after = false :=
  OgHoistLogicBad.verdict

end Core0.OgHoistLogicBad.Contracts

namespace Core0.OgHoldParams.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphHandoff OgData.Contracts

theorem g_eq : OgHoldParams.g = OgSpec.expected [
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT)] (.owned intT) [intT]), 1),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byBorrow, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT]), 5),
    ((OgSpec.descriptor [(.byBorrow, (.record intT intT)), (.byMut, intT), (.byBorrow, intT)] (.owned intT) [intT, intT, intT, intT, intT, intT, intT, intT]), 18),
    ((OgSpec.descriptor [(.byMut, intT), (.byBorrow, intT)] (.owned unitT) [intT]), 47),
    ((OgSpec.descriptor [] (.owned (.record intT intT)) [(.record intT intT)]), 53),
    ((OgSpec.descriptor [(.byMut, intT)] (.owned unitT) [intT, (.record intT intT), intT]), 57),
    ((OgSpec.descriptor [] (.owned unitT) [(.record intT intT), intT, intT]), 66),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byBorrow, intT)] (.owned intT) []), 78),
    ((OgSpec.descriptor [(.byBorrow, intT), (.byTake, intT)] (.owned intT) []), 79),
    ((OgSpec.descriptor [(.byMut, intT), (.byTake, intT)] (.owned unitT) []), 80),
    ((OgSpec.descriptor [(.byBorrow, intT)] (.owned intT) []), 81),
    ((OgSpec.descriptor [(.byTake, intT)] (.owned intT) []), 82),
    ((OgSpec.descriptor [] (.owned intT) []), 83)]
    ([
    (.eval (.call 6 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst])), (.lend (.Via 1 []))]) (.store (.Owner (2, [])) 4)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 6),
    (.declare 3 7),
    (.declare 5 8),
    (.declare 4 9),
    (.borrow .Shared (.Via 0 []) 10),
    (.eval (.call 7 [(.lend (.Via 2 [])), (.lend (.Via 3 []))]) (.store (.Owner (4, [])) 11)),
    (.eval (.call 0 [(.lend (.Via 1 [])), (.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 12)),
    (.endChild 13),
    (.fallTo 14),
    (.eval (.atom (.move (5, []))) (.store (.Owner (3, [])) 15)),
    (.declare 6 16),
    (.eval (.call 8 [(.lend (.Owner (3, []))), (.takeLiteral (.int (2 : Int)))]) (.store (.Owner (6, [])) 17))] ++
    [
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 19),
    (.declare 3 20),
    (.declare 6 21),
    (.declare 5 22),
    (.borrow .Shared (.Via 0 []) 23),
    (.eval (.call 8 [(.lend (.Via 3 [])), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (5, [])) 24)),
    (.eval (.call 0 [(.lend (.Via 1 [])), (.lend (.Owner (5, [])))]) (.store (.Owner (6, [])) 25)),
    (.endChild 26),
    (.fallTo 27),
    (.eval (.atom (.move (6, []))) (.store (.Owner (3, [])) 28)),
    (.declare 7 29),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (7, [])) 30)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (7, [])) 31)),
    (.eval (.call 9 [(.lend (.Via 1 [])), (.takeMove (7, []))]) (.ignore 32)),
    (.declare 4 33),
    (.declare 9 34)] ++
    [
    (.declare 8 35),
    (.borrow .Shared (.Via 0 []) 36),
    (.borrow .Shared (.Via 3 []) 37),
    (.eval (.call 0 [(.lend (.Via 2 [])), (.lend (.Via 4 []))]) (.store (.Owner (8, [])) 38)),
    (.eval (.call 1 [(.lend (.Via 2 [])), (.lend (.Via 4 [])), (.lend (.Owner (8, [])))]) (.store (.Owner (9, [])) 39)),
    (.endChild 40),
    (.fallTo 41),
    (.endChild 42),
    (.fallTo 43),
    (.eval (.atom (.move (9, []))) (.store (.Owner (4, [])) 44)),
    (.declare 10 45),
    (.eval (.call 8 [(.lend (.Owner (4, []))), (.takeExpr (.call 11 [(.takeExpr (.call 10 [(.lend (.Via 1 []))]))]))]) (.store (.Owner (10, [])) 46)),
    (.eval (.atom (.move (10, []))) .give),
    (.openRegion .block 48),
    (.declare 2 49),
    (.eval (.atom (.lit (.int (0 : Int)))) (.store (.Owner (2, [])) 50)),
    (.eval (.atom (.copyInt (.Via 1 []))) (.store (.Owner (2, [])) 51))] ++
    [
    (.eval (.call 9 [(.lend (.Via 0 [])), (.takeMove (2, []))]) (.ignore 52)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.atom (.lit (.record (.int (5 : Int)) (.int (6 : Int))))) (.store (.Owner (0, [])) 56)),
    (.eval (.atom (.move (0, []))) .give),
    (.openRegion .block 58),
    (.declare 2 59),
    (.eval (.call 4 []) (.store (.Owner (2, [])) 60)),
    (.declare 1 61),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (1, [])) 62)),
    (.declare 3 63),
    (.eval (.call 8 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1 : Int)))]) (.store (.Owner (3, [])) 64)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.lend (.Owner (3, [])))]) (.ignore 65)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 67),
    (.declare 0 68)] ++
    [
    (.eval (.atom (.lit (.int (3 : Int)))) (.store (.Owner (0, [.Fst])) 69)),
    (.eval (.call 12 []) (.store (.Owner (0, [.Snd])) 70)),
    (.declare 1 71),
    (.eval (.call 12 []) (.store (.Owner (1, [])) 72)),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.ignore 73)),
    (.declare 2 74),
    (.eval (.atom (.lit (.int (4 : Int)))) (.store (.Owner (2, [])) 75)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 76)),
    (.perform (.inspect (.copyInt (.Owner (0, [.Snd])))) 77),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give),
    (.eval (.atom (.lit (.int (0 : Int)))) .give)])
    [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none] := by rfl

theorem evidence_eq : OgHoldParams.evidence = [
    [
    row 1 [(.record off off), off, off] [],
    row 2 [(.record off off), off, off] [((.lOpen .block), [])],
    row 3 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 4 [(.record off off), off, onBit] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 5 [(.record off off), off, off, off, off, off, off] [],
    row 6 [(.record off off), off, off, off, off, off, off] [((.lOpen .block), [])],
    row 7 [(.record off off), off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 8 [(.record off off), off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 3)])],
    row 9 [(.record off off), off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])],
    row 10 [(.record off off), off, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])],
    row 11 [(.record off off), off, off, off, onBit, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])],
    row 12 [(.record off off), off, off, off, onBit, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])],
    row 13 [(.record off off), off, off, off, onBit, onBit, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])],
    row 14 [(.record off off), off, off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])]] ++
    [
    row 15 [(.record off off), off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])],
    row 16 [(.record off off), off, off, onBit, onBit, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])],
    row 17 [(.record off off), off, off, onBit, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 5), (.retireLocal 3)])]],
    [
    row 18 [(.record off off), off, off, off, off, off, off, off, off, off, off] [],
    row 19 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [])],
    row 20 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 3)])],
    row 21 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 6), (.retireLocal 3)])],
    row 22 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 23 [(.record off off), off, off, off, off, off, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 24 [(.record off off), off, off, off, off, onBit, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 25 [(.record off off), off, off, off, off, onBit, onBit, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 26 [(.record off off), off, off, off, off, onBit, onBit, off, off, off, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 27 [(.record off off), off, off, off, off, onBit, onBit, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])]] ++
    [
    row 28 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 29 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 30 [(.record off off), off, off, onBit, off, onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 31 [(.record off off), off, off, onBit, off, onBit, off, onBit, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 32 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 33 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 34 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 35 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 36 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 37 [(.record off off), off, off, onBit, off, onBit, off, off, off, off, off] [((.lChild .Shared (.param 2 []) (.mk [] (.param 2 [])) [(.Shared, (.param 2 []))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])]] ++
    [
    row 38 [(.record off off), off, off, onBit, off, onBit, off, off, onBit, off, off] [((.lChild .Shared (.param 2 []) (.mk [] (.param 2 [])) [(.Shared, (.param 2 []))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 39 [(.record off off), off, off, onBit, off, onBit, off, off, onBit, onBit, off] [((.lChild .Shared (.param 2 []) (.mk [] (.param 2 [])) [(.Shared, (.param 2 []))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 40 [(.record off off), off, off, onBit, off, onBit, off, off, onBit, onBit, off] [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 41 [(.record off off), off, off, onBit, off, onBit, off, off, onBit, onBit, off] [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 42 [(.record off off), off, off, onBit, off, onBit, off, off, onBit, onBit, off] [(.lHidden, []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 43 [(.record off off), off, off, onBit, off, onBit, off, off, onBit, onBit, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 44 [(.record off off), off, off, onBit, onBit, onBit, off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 45 [(.record off off), off, off, onBit, onBit, onBit, off, off, onBit, off, off] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])],
    row 46 [(.record off off), off, off, onBit, onBit, onBit, off, off, onBit, off, onBit] [((.lOpen .block), [(.retireLocal 10), (.retireLocal 8), (.retireLocal 9), (.retireLocal 4), (.retireLocal 7), (.retireLocal 5), (.retireLocal 6), (.retireLocal 3)])]],
    [
    row 47 [off, off, off] [],
    row 48 [off, off, off] [((.lOpen .block), [])],
    row 49 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])],
    row 50 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 51 [off, off, onBit] [((.lOpen .block), [(.retireLocal 2)])],
    row 52 [off, off, off] [((.lOpen .block), [(.retireLocal 2)])]],
    [
    row 53 [(.record off off)] [],
    row 54 [(.record off off)] [((.lOpen .block), [])],
    row 55 [(.record off off)] [((.lOpen .block), [(.retireLocal 0)])],
    row 56 [(.record onBit onBit)] [((.lOpen .block), [(.retireLocal 0)])]],
    [
    row 57 [off, off, (.record off off), off] [],
    row 58 [off, off, (.record off off), off] [((.lOpen .block), [])],
    row 59 [off, off, (.record off off), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 60 [off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 2)])],
    row 61 [off, off, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2)])],
    row 62 [off, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2)])],
    row 63 [off, onBit, (.record onBit onBit), off] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])],
    row 64 [off, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])],
    row 65 [off, onBit, (.record onBit onBit), onBit] [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])]],
    [
    row 66 [(.record off off), off, off] [],
    row 67 [(.record off off), off, off] [((.lOpen .block), [])],
    row 68 [(.record off off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 69 [(.record onBit off), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 70 [(.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 0)])],
    row 71 [(.record onBit onBit), off, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 72 [(.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 73 [(.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])],
    row 74 [(.record onBit onBit), onBit, off] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 75 [(.record onBit onBit), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]] ++
    [
    row 76 [(.record onBit onBit), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])],
    row 77 [(.record onBit onBit), onBit, onBit] [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]],
    [
    row 78 [off, off] []],
    [
    row 79 [off, onBit] []],
    [
    row 80 [off, onBit] []],
    [
    row 81 [off] []],
    [
    row 82 [onBit] []],
    [
    row 83 [] []]] := by rfl

theorem request_eq : request OgHoldParams.ifc OgHoldParams.own OgHoldParams.ph OgHoldParams.main_rows
    OgHoldParams.start OgHoldParams.result OgHoldParams.after := rfl

theorem verdict_type : validate11 OgHoldParams.g OgHoldParams.ifc OgHoldParams.own OgHoldParams.ph
    OgHoldParams.evidence 0 OgHoldParams.start OgHoldParams.main_rows OgHoldParams.result OgHoldParams.after = true :=
  OgHoldParams.verdict

end Core0.OgHoldParams.Contracts
