import Pilot.Exit
import Pilot.BackfillCore0

namespace Core0.Exit
open Pilot.Ownership

namespace Examples

def loan : loans := [(.Shared,(0,[]))]

def frames : Stack Nat :=
  [⟨.block,loan,[1]⟩, ⟨.iter 4 5,[],[2]⟩, ⟨.iter 8 9,loan,[3]⟩]

theorem returned : route (.ret unitVal) frames [] =
    some ([(loan ++ loan,1),(loan,2),(loan,3)],[],.leaveFn unitVal) := rfl

theorem broken : route (.brk (intVal 6)) frames [] =
    some ([(loan ++ loan,1),(loan,2)],loan,.leaveLoop 5 (intVal 6)) := rfl

theorem continued : route .next frames [] =
    some ([(loan ++ loan,1),(loan,2)],loan,.go 4) := rfl

theorem normal : route (.fall 7) frames loan =
    some ([(loan ++ loan ++ loan,1)],loan ++ loan,.go 7) := rfl

theorem stray : route (A := Nat) .next [⟨.block,loan,[1]⟩] [] = none := rfl

end Examples

theorem fallIteration : splitExit (A := Nat) (.fall 9) [⟨.iter 1 2,[],[]⟩] =
    some ([⟨.iter 1 2,[],[]⟩],[],.go 9) := rfl

end Core0.Exit
