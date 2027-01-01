import Pilot.Witness

set_option autoImplicit false

namespace Origins

abbrev Row := Nat × Env

def rowEq (x y : Row) : Decidable (x = y) := inferInstance

theorem presentExact (t : Table) (p : Nat) (e : Env) :
    present t p e = true ↔ (p,e) ∈ t := by
  simp [present]

namespace ValidatorCases

def p : Pilot.Ownership.place := (0,[])
def loan : Origin := .loan p
def clean : Env → Bool
  | [] => true
  | _ :: _ => false

def choices : Code :=
  [[(.bind 0 .scalar,1),(.bind 0 loan,1)],
   [(.use 0,1),(.last 0,2)],[(.write p,3)],[]]

def rows : Table := [(0,[]),(1,[(0,.scalar)]),(1,[(0,loan)]),(2,[]),(3,[])]

theorem loop_join : validate choices 0 clean rows = true := by rfl

theorem omitted_predecessor :
    validate choices 0 clean [(0,[]),(1,[(0,.scalar)]),(2,[]),(3,[])] = false := by rfl

theorem missing_back_state :
    validate [[(.bind 0 loan,0)]] 0 clean [(0,[])] = false := by rfl

theorem wrong_exit :
    validate [[(.bind 0 loan,1)],[]] 0 clean [(0,[]),(1,[(0,loan)])] = false := by rfl

theorem dangling : validate [[(.pass,1)]] 0 clean [(0,[]),(1,[])] = false := by rfl

theorem unknown : validate [[(.unknown,0)]] 0 clean [(0,[])] = false := by rfl

theorem empty_forgery : validate [[]] 0 clean [] = false := by rfl

end ValidatorCases
end Origins
