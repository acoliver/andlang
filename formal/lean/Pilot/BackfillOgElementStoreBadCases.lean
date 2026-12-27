import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgElementStoreBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.declare 4 7),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 8)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [.Fst])) 9)),
    (.eval (.call 1 []) (.store (.Owner (4, [.Snd])) 10)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (4, []))]) (.ignore 11)),
    (.perform (.watch 1 (0, []) []) 12),
    (.declare 2 13),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [.Fst])) 14)),
    (.eval (.call 1 []) (.store (.Owner (2, [.Snd])) 15)),
    (.declare 5 16),
    (.eval (.atom (.move (2, []))) (.store (.Owner (5, [])) 17)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 18),
    (.eval (.call 3 [(.takeMove (5, []))]) (.store (.Owner (0, [])) 19)),
    (.perform (.touch 1) 20),
    (.perform (.last 1) 21),
    (.perform (.last 1) 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((13, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((14, [(.int true), (.unit false), (.record (.int true) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((15, [(.int true), (.unit false), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((16, [(.int true), (.unit false), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_16 : List Row8 := [
    (((17, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((18, [(.int true), (.unit false), (.record (.int false) (.int false)), (.int true), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 4), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((25, [(.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0),
  (table_3_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgElementStoreBad

namespace Core0.OgElementWriteBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.record (.int (1)) (.int (2))))]) (.ignore 7)),
    (.declare 3 8),
    (.perform (.inspect (.copyInt (.Via 0 []))) 9),
    (.eval (.call 5 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.test 10 17)),
    (.openRegion .block 11),
    (.eval (.call 0 [(.takeMove (1, []))]) (.test 12 16)),
    (.openRegion .block 13),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 14)),
    (.fallTo 15),
    (.fallTo 26),
    (.fallTo 17),
    (.openRegion .block 18),
    (.declare 4 19),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (4, [])) 20)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 21),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.declare 2 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.store (.Owner (2, [])) 24)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (3, [])) 25)),
    (.fallTo 26),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 28),
    (.declare 0 29),
    (.declare 1 30),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [])) 31)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.store (.Owner (0, [])) 32)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 33),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int true)]), []), (([], []), [])),
    (((2, [(.int true)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((17, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((20, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((20, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.int true), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.int true), (.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((27, [(.int false), (.int false)]), []), (([], []), [])),
    (((28, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((29, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((34, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((35, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((36, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((37, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.int ()))) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgElementWriteBad

namespace Core0.OgEnumCopy
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.unit ()) (.record (.record (.int (0)) (.int (0))) (.int (0))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 5)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 6 8)),
    (.openRegion .block 7),
    (.fallTo 24),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 9 18)),
    (.openRegion .block 10),
    (.declare 1 11),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst, .Fst])))) (.store (.Owner (1, [])) 12)),
    (.declare 2 13),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd, .Fst, .Snd])))) (.store (.Owner (2, [])) 14)),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.record (.int (0)) (.int (0))) (.int (0))))))) (.store (.Owner (0, [])) 15)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 16),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 17),
    (.fallTo 24),
    (.openRegion .block 19),
    (.perform (.watch 4 (0, [.Snd, .Snd, .Snd]) []) 20),
    (.perform (.touch 4) 21),
    (.perform (.last 4) 22)]

def code_22 : List Node := [
    (.perform (.last 4) 23),
    (.fallTo 24),
    (.perform (.last 4) 25),
    (.perform (.last 4) 26),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false)))), (.int false), (.int false), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(4, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(4, [])]), []))]

def table_0_16 : List Row8 := [
    (((26, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(4, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(4, [])]), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int true), (.int false), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int false), (.int false), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((16, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.int true), (.int true), (.unit false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((27, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((28, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.record (.int ()) (.int ())) (.int ())))), (.int ()), (.int ()), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.record (.int ()) (.int ())) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 5 = true := by rfl
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 1 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (
    OgRows.advance frame_0_25 (by rfl))))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgEnumCopy

namespace Core0.OgEnumView
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.unit ()) (.record (.record (.int (0)) (.int (0))) (.int (0))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 5)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 6 13)),
    (.openRegion .block 7),
    (.perform (.watch 2 (0, [.Snd, .Snd, .Snd]) []) 8),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.record (.int (0)) (.int (0))) (.int (0))))))) (.store (.Owner (0, [])) 9)),
    (.perform (.touch 2) 10),
    (.perform (.last 2) 11),
    (.perform (.last 2) 12),
    (.fallTo 15),
    (.openRegion .block 14),
    (.fallTo 15),
    (.perform (.last 2) 16),
    (.perform (.last 2) 17),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false)))), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false)))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((14, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd, .Snd]))))], [(2, [])]), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.unit true) (.record (.record (.int true) (.int true)) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((18, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((19, [(.record (.int false) (.record (.unit false) (.record (.record (.int false) (.int false)) (.int false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.record (.int ()) (.int ())) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.record (.int ()) (.int ())) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgEnumView

namespace Core0.OgFieldIndex
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (2, [])) 4)),
    (.declare 3 5),
    (.eval (.call 4 [(.lend (.Owner (2, [.Snd]))), (.lend (.Owner (2, [.Snd])))]) (.store (.Owner (3, [])) 6)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 8),
    (.declare 4 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 10)),
    (.declare 5 11),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 12)),
    (.declare 3 13),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 14)),
    (.openRegion (.iter 14 14) 15),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeExpr (.call 5 [(.lend (.Via 1 []))]))]) (.test 16 24)),
    (.openRegion .block 17),
    (.declare 6 18),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 19)),
    (.eval (.atom (.copyInt (.Owner (5, [.Snd])))) (.store (.Owner (6, [])) 20)),
    (.eval (.call 7 [(.lend (.Via 2 [])), (.takeMove (6, []))]) (.ignore 21)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (3, [])) 22))]

def code_22 : List Node := [
    (.fallTo 23),
    (.continueLoop),
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 27),
    (.eval (.atom (.lit (.int (1)))) (.store (.Via 1 [.Fst]) 28)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.store (.Via 0 []) 29)),
    (.eval (.call 6 [(.lend (.Via 0 [])), (.takeLiteral (.int (2)))]) (.store (.Via 0 []) 30)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 32),
    (.declare 0 33),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 34)),
    (.declare 5 35),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 36)),
    (.eval (.call 8 []) (.store (.Owner (5, [.Fst])) 37)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (5, [.Snd])) 38)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (5, []))]) (.ignore 39)),
    (.declare 6 40),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 41)),
    (.eval (.call 8 []) (.store (.Owner (6, [.Fst])) 42)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (6, [.Snd])) 43)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeMove (6, []))]) (.ignore 44))]

def code_44 : List Node := [
    (.declare 1 45),
    (.eval (.atom (.lit (.record (.int (1)) (.int (0))))) (.store (.Owner (1, [])) 46)),
    (.declare 2 47),
    (.eval (.call 8 []) (.store (.Owner (2, [])) 48)),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.int (1)))]) (.ignore 49)),
    (.declare 3 50),
    (.eval (.call 8 []) (.store (.Owner (3, [])) 51)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (2, []))), (.lend (.Owner (3, [])))]) (.ignore 52)),
    (.declare 4 53),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [.Fst])) 54)),
    (.eval (.atom (.copyInt (.Owner (1, [.Snd])))) (.store (.Owner (4, [.Snd])) 55)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (4, [])))]) (.ignore 56)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 57)),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 58),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 59),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.int false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.int false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((15, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((24, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((25, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((21, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((22, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.int false), (.int false), (.int false), (.int true), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 14 14)), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((26, [(.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((27, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((28, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((29, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((30, [(.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((31, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((32, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((33, [(.int false), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((39, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.record (.int false) (.int false)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((47, [(.int true), (.record (.int true) (.int true)), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((50, [(.int true), (.record (.int true) (.int true)), (.int true), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.int false)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_3_24 : List Row8 := [
    (((55, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.record (.int true) (.int true)), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((60, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((61, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((62, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((63, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((64, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((65, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byMut, (.int ()))] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byMut, (.int ())), (.byMut, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0),
  (table_3_0 ++ table_3_8 ++ table_3_16 ++ table_3_24),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 5 = true := by rfl
theorem frame_3_25 : segment (rows evidence 3) (check g own ph evidence 3) 25 4 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (
    OgRows.advance frame_3_25 (by rfl))))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_3) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgFieldIndex

namespace Core0.OgFieldIndexBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.declare 4 7),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 8)),
    (.eval (.call 2 []) (.store (.Owner (4, [.Fst])) 9)),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [.Snd])) 10)),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 11)),
    (.perform (.watch 2 (1, []) []) 12),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.ignore 13)),
    (.declare 5 14),
    (.perform (.touch 2) 15),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 16)),
    (.perform (.last 2) 17),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 19),
    (.declare 0 20),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (0, [])) 21)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 22))]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int false) (.int false)), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.int true), (.unit false), (.int true), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int true), (.unit false), (.int true), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), []))]

def table_1_0 : List Row8 := [
    (((18, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((19, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((20, [(.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((24, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((25, [(.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgFieldIndexBad

namespace Core0.OgFlow
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 2 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 0 7),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 8)),
    (.declare 1 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 10)),
    (.openRegion (.iter 10 10) 11),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (3)))])), (.takeExpr (.call 3 [(.lend (.Owner (0, [.Snd]))), (.takeLiteral (.int (0)))]))]) (.test 12 24)),
    (.openRegion .block 13),
    (.eval (.call 2 [(.lend (.Owner (0, [.Fst]))), (.lend (.Owner (1, [])))]) (.store (.Owner (0, [.Fst])) 14)),
    (.eval (.call 3 [(.lend (.Owner (0, [.Fst]))), (.takeLiteral (.int (2)))]) (.test 15 18)),
    (.openRegion .block 16),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (0, [.Snd])) 17)),
    (.fallTo 21),
    (.openRegion .block 19),
    (.eval (.call 5 [(.lend (.Owner (0, [.Fst])))]) (.store (.Owner (0, [.Snd])) 20)),
    (.fallTo 21),
    (.eval (.call 3 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.fallTo 23),
    (.continueLoop),
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((24, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((17, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 10 10)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((26, [(.int false), (.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((27, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((28, [(.int true), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (by rfl)))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgFlow

namespace Core0.OgForEach
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 5 6),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 7)),
    (.declare 6 8),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 9)),
    (.declare 1 10),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 11)),
    (.declare 2 12),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [.Fst])) 13)),
    (.eval (.call 4 []) (.store (.Owner (2, [.Snd])) 14)),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeMove (2, []))]) (.ignore 15)),
    (.perform (.watch 5 (1, []) []) 16),
    (.openRegion (.iter 16 16) 17),
    (.perform (.touch 5) 18),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 19 36)),
    (.openRegion .block 20),
    (.perform (.watch 6 (1, []) []) 21),
    (.openRegion (.iter 21 21) 22)]

def code_22 : List Node := [
    (.perform (.touch 6) 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 24 32)),
    (.openRegion .block 25),
    (.eval (.call 7 [(.lend (.Owner (6, [.Fst]))), (.lend (.Via 0 []))]) (.test 26 30)),
    (.openRegion .block 27),
    (.perform (.last 5) 28),
    (.perform (.last 6) 29),
    (.eval (.atom (.copyInt (.Owner (5, [.Fst])))) .give),
    (.fallTo 31),
    (.continueLoop),
    (.perform (.last 6) 33),
    (.fallTo 34),
    (.fallTo 35),
    (.continueLoop),
    (.perform (.last 5) 37),
    (.fallTo 38),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 39)),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [])) 43)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 44))]

def code_44 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.record (.int true) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.record (.int true) (.int true)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((15, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((17, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((18, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((19, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), []))]

def table_1_16 : List Row8 := [
    (((36, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((20, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((37, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((38, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((39, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []))]

def table_1_24 : List Row8 := [
    (((24, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((32, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((25, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((33, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((26, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((30, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((34, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((27, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []))]

def table_1_32 : List Row8 := [
    (((31, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((35, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((28, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(6, (.loan (.loc (1, []))))], [(6, [])]), [])),
    (((29, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((40, [(.int false)]), []), (([], []), [])),
    (((41, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((42, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((45, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((46, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((47, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((48, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((49, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.record (.int ()) (.int ())), (.unit ()), (.unit ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 5 = true := by rfl
theorem frame_1_30 : segment (rows evidence 1) (check g own ph evidence 1) 30 5 = true := by rfl
theorem frame_1_35 : segment (rows evidence 1) (check g own ph evidence 1) 35 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (
    OgRows.advance frame_1_30 (
    OgRows.advance frame_1_35 (by rfl))))))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgForEach

namespace Core0.OgForEachMut
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 5),
    (.declare 5 6),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 7)),
    (.declare 6 8),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 9)),
    (.declare 1 10),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 11)),
    (.declare 2 12),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [.Fst])) 13)),
    (.eval (.call 4 []) (.store (.Owner (2, [.Snd])) 14)),
    (.eval (.call 5 [(.lend (.Owner (1, []))), (.takeMove (2, []))]) (.ignore 15)),
    (.perform (.watch 5 (1, []) []) 16),
    (.openRegion (.iter 16 16) 17),
    (.perform (.touch 5) 18),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 19 35)),
    (.openRegion .block 20),
    (.perform (.watch 6 (1, []) []) 21),
    (.openRegion (.iter 21 21) 22)]

def code_22 : List Node := [
    (.perform (.touch 6) 23),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.test 24 31)),
    (.openRegion .block 25),
    (.eval (.call 7 [(.lend (.Owner (6, [.Fst]))), (.lend (.Via 0 []))]) (.test 26 29)),
    (.openRegion .block 27),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 28)),
    (.fallTo 29),
    (.fallTo 30),
    (.continueLoop),
    (.perform (.last 6) 32),
    (.fallTo 33),
    (.fallTo 34),
    (.continueLoop),
    (.perform (.last 5) 36),
    (.fallTo 37),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 38)),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 40),
    (.declare 0 41),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [])) 42)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 43)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int false) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.record (.int true) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.record (.int true) (.int true)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((15, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((17, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((18, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((19, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), []))]

def table_1_16 : List Row8 := [
    (((35, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((20, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((36, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((37, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((38, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []))]

def table_1_24 : List Row8 := [
    (((24, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((31, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((25, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((32, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((26, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((29, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((33, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), [])),
    (((27, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), []))]

def table_1_32 : List Row8 := [
    (((30, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 21 21)), []), ((.lOpen .block), []), ((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, [])))), (6, (.loan (.loc (1, []))))], [(6, []), (5, [])]), [])),
    (((34, [(.int false), (.int true), (.record (.int false) (.int false)), (.unit false), (.unit false), (.record (.int true) (.int true)), (.record (.int true) (.int true))]), [((.lOpen (.iter 16 16)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 6), (.retireLocal 5)])]), (([(5, (.loan (.loc (1, []))))], [(5, [])]), []))]

def table_2_0 : List Row8 := [
    (((39, [(.int false)]), []), (([], []), [])),
    (((40, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((41, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((44, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((45, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((46, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((47, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((48, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.record (.int ()) (.int ())), (.unit ()), (.unit ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24 ++ table_1_32),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgForEachMut

namespace Core0.OgForEachShared
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeExpr (.call 4 [(.lend (.Owner (3, [.Fst]))), (.takeExpr (.call 3 [(.takeExpr (.call 2 [(.lend (.Owner (3, [.Snd])))]))]))]))]) (.store (.Owner (1, [])) 10)),
    (.fallTo 11),
    (.continueLoop),
    (.fallTo 13),
    (.eval (.atom (.copyInt (.Owner (1, [])))) .give),
    (.openRegion .block 15),
    (.declare 4 16),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 17)),
    (.declare 0 18),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 19)),
    (.declare 1 20),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [.Fst])) 21)),
    (.eval (.call 5 []) (.store (.Owner (1, [.Snd])) 22))]

def code_22 : List Node := [
    (.eval (.call 6 [(.lend (.Owner (0, []))), (.takeMove (1, []))]) (.ignore 23)),
    (.declare 2 24),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 25)),
    (.perform (.watch 4 (0, []) []) 26),
    (.openRegion (.iter 26 26) 27),
    (.perform (.touch 4) 28),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 29 33)),
    (.openRegion .block 30),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [.Fst])))]) (.store (.Owner (2, [])) 31)),
    (.fallTo 32),
    (.continueLoop),
    (.perform (.last 4) 34),
    (.fallTo 35),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 36),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 37)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((12, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((14, [(.int false), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((15, [(.int false), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((19, [(.int true), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((20, [(.int true), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((21, [(.int true), (.record (.int true) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((22, [(.int true), (.record (.int true) (.int true)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((23, [(.int true), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((24, [(.int true), (.record (.int false) (.int false)), (.int false), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((25, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((26, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((27, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((28, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((29, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), []))]

def table_1_16 : List Row8 := [
    (((33, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((30, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((34, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((31, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), []), ((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((35, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((32, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen (.iter 26 26)), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([(4, (.loan (.loc (0, []))))], [(4, [])]), [])),
    (((36, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), [])),
    (((37, [(.int true), (.record (.int false) (.int false)), (.int true), (.unit false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0), (.retireLocal 4)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((38, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((39, [(.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((40, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((41, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((42, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((43, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.int ())), (.int ()), (.unit ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (by rfl)))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgForEachShared
