import Pilot.BackfillGraphHandoff

set_option autoImplicit false

namespace Core0.OgData
open Pilot.Ownership CallGraph

def program (fs : List (Core2.Definition × Nat)) (code : List Node)
    (receivers : List (Option (access × Nat))) : Program :=
  ⟨fs, fun pc => code[pc]?, fun pc => receivers[pc]?.join⟩
end Core0.OgData

namespace Core0.OgMoved
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3)]
  [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) .give),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 8)),
    (.declare 2 9),
    (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (2, [])) 10)),
    (.eval (.atom (.lit (.unit ()))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int true) (.int true))]), []), (([], []), [])),
    (((2, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((3, [(.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgMoved

namespace Core0.OgBranchMoved
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
  [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) .give),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 8)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (0)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 11)),
    (.fallTo 12),
    (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 13)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int true) (.int true))]), []), (([], []), [])),
    (((2, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((3, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))],
  [
    (((14, [(.int false), (.int true)]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgBranchMoved

namespace Core0.OgLoopMoved
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16)]
  [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd])))) .give),
    (.openRegion .block 4),
    (.declare 0 5),
    (.eval (.atom (.lit (.record (.int (1)) (.int (1))))) (.store (.Owner (0, [])) 6)),
    (.declare 1 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 8)),
    (.openRegion (.iter 8 8) 9),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.takeLiteral (.int (2)))]) (.test 10 14)),
    (.openRegion .block 11),
    (.eval (.call 0 [(.takeMove (0, []))]) (.store (.Owner (1, [])) 12)),
    (.fallTo 13),
    (.continueLoop),
    (.fallTo 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int true) (.int true))]), []), (([], []), [])),
    (((2, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), []))],
  [
    (((3, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))],
  [
    (((16, [(.int false), (.int true)]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgLoopMoved

namespace Core0.OgPairReassignBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
  [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (2, []) []) 7),
    (.perform (.watch 1 (0, []) []) 8),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 9)),
    (.perform (.touch 1) 10),
    (.perform (.last 1) 11),
    (.perform (.last 1) 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (2, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))],
  [
    (((13, []), []), (([], []), []))],
  [
    (((14, [(.int false)]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgPairReassignBad

namespace Core0.OgPairAliasBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 18), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19)]
  [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (3, []) []) 7),
    (.perform (.watch 1 (0, []) []) 8),
    (.perform (.alias 2 1) 9),
    (.perform (.watch 1 (3, []) []) 10),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 11)),
    (.perform (.touch 2) 12),
    (.perform (.last 2) 13),
    (.perform (.touch 1) 14),
    (.perform (.last 1) 15),
    (.perform (.last 1) 16),
    (.perform (.last 2) 17),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.int false), (.unit false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((9, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, [])))), (2, (.loan (.loc (0, []))))], [(2, []), (1, [])]), [])),
    (((10, [(.int true), (.unit false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (3, [])))), (2, (.loan (.loc (0, []))))], [(1, []), (2, [])]), []))],
  [
    (((18, []), []), (([], []), []))],
  [
    (((19, [(.int false)]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgPairAliasBad

namespace Core0.OgPairFieldsBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
  [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd])) 7)),
    (.perform (.watch 1 (0, [.Fst]) []) 8),
    (.eval (.call 2 [(.lend (.Owner (0, [.Fst])))]) (.ignore 9)),
    (.perform (.touch 1) 10),
    (.perform (.last 1) 11),
    (.perform (.last 1) 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int false) (.int false)), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []))],
  [
    (((13, []), []), (([], []), []))],
  [
    (((14, [(.int false)]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgPairFieldsBad

namespace Core0.OgPairCopyPayloadBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17)]
  [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 4)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd])) 5)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 6 13)),
    (.openRegion .block 7),
    (.perform (.watch 2 (0, [.Snd, .Snd]) []) 8),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 9)),
    (.perform (.touch 2) 10),
    (.perform (.last 2) 11),
    (.perform (.last 2) 12),
    (.fallTo 13),
    (.perform (.last 2) 14),
    (.perform (.last 2) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.int false))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [])]), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.int true))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))],
  [
    (((16, []), []), (([], []), []))],
  [
    (((17, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgPairCopyPayloadBad

namespace Core0.OgPairMatchArmBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)),
    (.openRegion .block 8),
    (.perform (.watch 2 (0, [.Snd, .Snd]) [.Fst]) 9),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Snd]) 10),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 11)),
    (.perform (.touch 2) 12),
    (.perform (.touch 3) 13),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.perform (.last 2) 16),
    (.perform (.last 3) 17),
    (.fallTo 20),
    (.openRegion .block 19),
    (.fallTo 20),
    (.perform (.last 2) 21),
    (.perform (.last 3) 22),
    (.perform (.last 2) 23),
    (.perform (.last 3) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))],
  [
    (((25, []), []), (([], []), []))],
  [
    (((26, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgPairMatchArmBad

namespace Core0.OgPairPatternBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)]
  [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)),
    (.openRegion .block 8),
    (.perform (.watch 2 (0, [.Snd, .Snd]) [.Fst]) 9),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Snd]) 10),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 11)),
    (.perform (.touch 2) 12),
    (.perform (.touch 3) 13),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.perform (.last 2) 16),
    (.perform (.last 3) 17),
    (.fallTo 18),
    (.perform (.last 2) 19),
    (.perform (.last 3) 20),
    (.perform (.last 2) 21),
    (.perform (.last 3) 22),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))],
  [
    (((23, []), []), (([], []), []))],
  [
    (((24, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]]
def main_rows : List Row8 := [
    (((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := (.unit ())
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by rfl
end Core0.OgPairPatternBad
