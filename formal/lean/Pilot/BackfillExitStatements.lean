import Pilot.BackfillExit

namespace Core0.Exit
open Pilot.Ownership

-- Exit.v, Section Route. Lean's drain takes the kept stack before the outgoing stack.
universe u
variable {A : Type u}

example : ∀ j (s out keep : Stack A) t,
    splitExit j s = some (out,keep,t) ↔ Exits j s out keep t := @splitExact A

example : ∀ j (s out keep : Stack A) t, Exits j s out keep t → s = out ++ keep :=
  @partition A

example : ∀ saved (out keep : Stack A),
    (drain saved keep out).map Prod.snd = out.bind Region.actions := drainedOnce

example : ∀ a b : Stack A, liveLoans (a ++ b) = liveLoans a ++ liveLoans b := liveAppend

example : ∀ saved (out keep : Stack A) ls a, (ls,a) ∈ drain saved keep out →
    ∃ pre, ls = pre ++ (liveLoans keep ++ saved) := retains

example : ∀ j (s : Stack A) saved out keep t, splitExit j s = some (out,keep,t) →
    Exits j s out keep t ∧ s = out ++ keep ∧
    (drain saved keep out).map Prod.snd = out.bind Region.actions ∧
    ∀ ls a, (ls,a) ∈ drain saved keep out → ∃ pre, ls = pre ++ (liveLoans keep ++ saved) :=
  fun _ _ saved _ _ _ h => exitSafety saved h

example : ∀ s : Stack A, nearest s = none ↔ ∀ r ∈ s, r.kind = .block := noIteration

example : ∀ j (s : Stack A), splitExit j s = destination j s := routing

example : ∀ j (s out keep : Stack A) t,
    Exits j s out keep t ↔ destination j s = some (out,keep,t) := @exitsExact A

example : ∀ saved (keep out : Stack A),
    out.foldr annotate (liveLoans keep ++ saved,[]) =
    (liveLoans (out ++ keep) ++ saved,drain saved keep out) := annotated

example : ∀ j (s : Stack A) saved,
    route j s saved = (destination j s).map fun (out,keep,t) =>
      ((out.foldr annotate (liveLoans keep ++ saved,[])).2,liveLoans keep ++ saved,t) :=
  routeExact

open Examples

example : loan = [(.Shared,(0,[]))] := rfl
example : frames = [⟨.block,loan,[1]⟩, ⟨.iter 4 5,[],[2]⟩, ⟨.iter 8 9,loan,[3]⟩] := rfl

example : route (.ret unitVal) frames [] =
    some ([(loan ++ loan,1),(loan,2),(loan,3)],[],.leaveFn unitVal) := returned
example : route (.brk (intVal 6)) frames [] =
    some ([(loan ++ loan,1),(loan,2)],loan,.leaveLoop 5 (intVal 6)) := broken
example : route .next frames [] =
    some ([(loan ++ loan,1),(loan,2)],loan,.go 4) := continued
example : route (.fall 7) frames loan =
    some ([(loan ++ loan ++ loan,1)],loan ++ loan,.go 7) := normal
example : route (A := Nat) .next [⟨.block,loan,[1]⟩] [] = none := stray
example : splitExit (A := Nat) (.fall 9) [⟨.iter 1 2,[],[]⟩] =
    some ([⟨.iter 1 2,[],[]⟩],[],.go 9) := fallIteration

example : Region (A := Type) := ⟨.block, [], [Nat, Bool]⟩
example : route (A := Type) (.fall 4) [⟨.block, [], [Nat, Bool]⟩] [] =
    some ([( [], Nat), ([], Bool)], [], .go 4) := rfl

/- `Prop` may be the action carrier, so proposition-valued actions work. The
   carrier itself must still be a type; a proposition such as `True` is not. -/
example : Region (A := Prop) := ⟨.block, [], [True, False]⟩

end Core0.Exit
