import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgSample1
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.int ()))), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.int ())))), (.byBorrow, (.record (.int ()) (.record (.int ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.record (.int ()) (.int ()))), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12)]
  [
    (.eval (.call 5 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Via 0 [.Snd]) 3)),
    (.eval (.atom (.lit (.int (3)))) .give),
    (.openRegion .block 5),
    (.eval (.atom (.copyInt (.Via 0 [.Fst]))) .give),
    (.openRegion .block 7),
    (.eval (.atom (.lit (.int (7)))) .give),
    (.openRegion .block 9),
    (.eval (.atom (.copyInt (.Via 1 [.Snd, .Snd]))) .give),
    (.openRegion .block 11),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) .give),
    (.openRegion .block 13),
    (.declare 0 14),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 15)),
    (.declare 1 16),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.store (.Owner (1, [])) 17)),
    (.eval (.atom (.copyInt (.Owner (1, [])))) (.store (.Owner (0, [.Fst])) 18)),
    (.declare 2 19),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.takeLiteral (.int (9)))]) (.store (.Owner (2, [])) 20)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (0, [.Snd])) 21)),
    (.declare 3 22),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 23)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (0, [.Fst])) 24)),
    (.declare 4 25),
    (.eval (.atom (.lit (.record (.int (4)) (.record (.int (5)) (.int (6)))))) (.store (.Owner (4, [])) 26)),
    (.declare 5 27),
    (.eval (.atom (.lit (.record (.int (7)) (.record (.int (8)) (.int (9)))))) (.store (.Owner (5, [])) 28)),
    (.eval (.call 3 [(.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (0, [.Snd])) 29)),
    (.declare 6 30),
    (.eval (.atom (.move (0, []))) (.store (.Owner (6, [])) 31)),
    (.declare 7 32),
    (.eval (.call 4 [(.takeMove (6, []))]) (.store (.Owner (7, [])) 33)),
    (.eval (.atom (.lit (.unit ()))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int false) (.int false)), (.int true)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((4, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((5, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((6, []), []), (([], []), [])),
    (((7, []), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((8, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), []), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((10, [(.record (.int true) (.int true))]), []), (([], []), [])),
    (((11, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((12, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.int true)), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.int true)), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.int true)), (.int true), (.int true), (.int false), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.record (.int false) (.int false))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((30, [(.record (.int true) (.int true)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.record (.int true) (.record (.int true) (.int true))), (.record (.int true) (.record (.int true) (.int true))), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_5_0 : segment (rows evidence 5) (check g own ph evidence 5) 0 5 = true := by rfl
theorem frame_5_5 : segment (rows evidence 5) (check g own ph evidence 5) 5 5 = true := by rfl
theorem frame_5_10 : segment (rows evidence 5) (check g own ph evidence 5) 10 5 = true := by rfl
theorem frame_5_15 : segment (rows evidence 5) (check g own ph evidence 5) 15 5 = true := by rfl
theorem frame_5_20 : segment (rows evidence 5) (check g own ph evidence 5) 20 2 = true := by rfl
theorem frame_5 : (rows evidence 5).all (check g own ph evidence 5) = true :=
  OgRows.advance frame_5_0 (
    OgRows.advance frame_5_5 (
    OgRows.advance frame_5_10 (
    OgRows.advance frame_5_15 (
    OgRows.advance frame_5_20 (by rfl)))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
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
  · exact both (both (frame (by rfl) frame_5) (by rfl)) (by rfl)
  rfl
end Core0.OgSample1
